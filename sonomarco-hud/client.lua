local ESX = exports["es_extended"]:getSharedObject()

Citizen.CreateThread(function()
    DecorRegister("k_odometer", 1) 
    math.randomseed(GetGameTimer())
end)

local ms_inVehicle = false
local ms_currentVehicle = nil
local ms_currentGear = 0 
local ms_maxGears = 5 
local ms_engineStress = 0 
local ms_lastStall = 0 
local ms_isManual = true 

local ms_cachedTorque = 1.0
local ms_cachedMaxSpeed = 400.0
local ms_currentSpeed = 0.0

local ms_hunger = 100
local ms_thirst = 100
local ms_stress = 0
local ms_lastPos = nil 

local ms_lastSentSpeed = -1
local ms_lastSentGear = -10
local ms_lastSentHealth = -1

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.IntervalloAggiornamentoStato)
        if ESX then
            TriggerEvent('esx_status:getStatus', 'hunger', function(status) if status then ms_hunger = status.getPercent() end end)
            TriggerEvent('esx_status:getStatus', 'thirst', function(status) if status then ms_thirst = status.getPercent() end end)
            TriggerEvent('esx_status:getStatus', 'stress', function(status) if status then ms_stress = status.getPercent() end end)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5)
        
        if Config.NascondiMinimap then
            DisplayRadar(false)
        end
        
        if Config.NascondiHudGTA then
            HideHudComponentThisFrame(1) HideHudComponentThisFrame(2) HideHudComponentThisFrame(3) 
            HideHudComponentThisFrame(4) HideHudComponentThisFrame(6) HideHudComponentThisFrame(7) 
            HideHudComponentThisFrame(8) HideHudComponentThisFrame(9) HideHudComponentThisFrame(19)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        if ms_inVehicle and DoesEntityExist(ms_currentVehicle) then
            Citizen.Wait(0)
            
            if ms_isManual then
                if IsControlJustPressed(0, 21) then if ms_currentGear < ms_maxGears then ms_currentGear = ms_currentGear + 1 end end
                if IsControlJustPressed(0, 36) then if ms_currentGear > -1 then ms_currentGear = ms_currentGear - 1 end end

                SetVehicleEngineTorqueMultiplier(ms_currentVehicle, ms_cachedTorque)
                
                if ms_currentGear == -1 then
                    SetVehicleMaxSpeed(ms_currentVehicle, Config.LimitiVelocitaMarce[-1] / 3.6)
                    DisableControlAction(0, 71, true) 
                else
                    SetVehicleMaxSpeed(ms_currentVehicle, ms_cachedMaxSpeed / 3.6)
                    if IsControlPressed(0, 72) and ms_currentSpeed < 1.0 then DisableControlAction(0, 72, true) end
                end
                
                if ms_currentGear == 0 and ms_currentSpeed < 2.0 then SetVehicleHandbrake(ms_currentVehicle, true)
                else SetVehicleHandbrake(ms_currentVehicle, false) end
            else
                SetVehicleEngineTorqueMultiplier(ms_currentVehicle, 1.0)
                SetVehicleHandbrake(ms_currentVehicle, false)
            end
        else
            Citizen.Wait(1000) 
        end
    end
end)

Citizen.CreateThread(function()
    local ms_ped = PlayerPedId()
    
    while true do
        Citizen.Wait(150)
        
        ms_ped = PlayerPedId()
        local ms_veh = GetVehiclePedIsIn(ms_ped, false)
        local ms_isDriver = (GetPedInVehicleSeat(ms_veh, -1) == ms_ped)
        
        local ms_health = GetEntityHealth(ms_ped) - 100
        if ms_health < 0 then ms_health = 0 end
        local ms_armor = GetPedArmour(ms_ped)
        SendNUIMessage({ type="updateStatus", health=ms_health, armor=ms_armor, food=ms_hunger, thirst=ms_thirst, stress=ms_stress, showStress=Config.MostraStress })

        if ms_isDriver and not IsThisModelABicycle(GetEntityModel(ms_veh)) then
            
            if not ms_inVehicle then
                ms_inVehicle = true
                ms_currentVehicle = ms_veh
                ms_currentGear = 0
                ms_engineStress = 0
                ms_maxGears = GetVehicleHighGear(ms_veh)
                if ms_maxGears < 4 then ms_maxGears = 4 end
                
                local vClass = GetVehicleClass(ms_veh)
                
                if Config.UsaMarceManuali == false then
                    ms_isManual = false
                elseif vClass == 8 or vClass == 13 or vClass == 14 or vClass == 15 or vClass == 16 then
                    ms_isManual = false
                else
                    ms_isManual = true
                end

                ms_lastPos = GetEntityCoords(ms_veh)
                if not DecorExistOn(ms_veh, "k_odometer") then DecorSetFloat(ms_veh, "k_odometer", 0.0) end
                SendNUIMessage({ type = "toggle", show = true })
                
                ms_lastSentSpeed = -1 
            end

            ms_currentSpeed = GetEntitySpeed(ms_veh) * 3.6
            local ms_rpm = GetVehicleCurrentRpm(ms_veh)
            local ms_vehHealth = GetVehicleEngineHealth(ms_veh)
            
            local ms_fuelLevel = 100.0
            if Config.GestisciBenzina then
                ms_fuelLevel = GetVehicleFuelLevel(ms_veh)
            end

            local ms_engineOn = GetIsVehicleEngineRunning(ms_veh)

            local ms_pos = GetEntityCoords(ms_veh)
            if ms_lastPos then
                local ms_dist = #(ms_pos - ms_lastPos)
                if ms_dist > 0.1 then DecorSetFloat(ms_veh, "k_odometer", DecorGetFloat(ms_veh, "k_odometer") + ms_dist) end
            end
            ms_lastPos = ms_pos
            local ms_totalKm = DecorGetFloat(ms_veh, "k_odometer") / 1000.0

            local ms_tempTorque = 1.0
            local ms_limit = 999.0 

            if ms_isManual then
                local ms_gearLimit = Config.LimitiVelocitaMarce[ms_currentGear] or 350.0
                
                if ms_engineOn and ms_vehHealth > 0 then
                    local ms_ideal = 8
                    if ms_currentSpeed < 10 then ms_ideal = 1 else
                        for g = 1, 8 do 
                            if Config.LimitiVelocitaMarce[g] and ms_currentSpeed < Config.LimitiVelocitaMarce[g] then 
                                ms_ideal = g 
                                break 
                            end 
                        end
                    end

                    if Config.DannoFuorigiriAttivo and ms_currentGear > 0 and ms_currentSpeed > (ms_gearLimit + Config.TolleranzaFuorigiri) and (ms_ideal - ms_currentGear) > 1 then
                        SetVehicleEngineHealth(ms_veh, 0.0)
                        SetVehicleEngineOn(ms_veh, false, true, true)
                        SetVehicleUndriveable(ms_veh, true)
                        ShakeGameplayCam("VIBRATE_SHAKE", 1.0)
                        ms_tempTorque = 0.0
                        ms_limit = ms_gearLimit 
                    else
                        if Config.SpegnimentoAutoInPartenza and ms_currentGear > Config.MarciaSpegnimento and ms_currentSpeed < Config.VelocitaSpegnimento and IsControlPressed(0, 71) then
                            if GetGameTimer() - ms_lastStall > 2000 then
                                SetVehicleEngineOn(ms_veh, false, true, true)
                                ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.05)
                                ms_lastStall = GetGameTimer()
                            end
                            ms_tempTorque = 0.0
                        end
                        
                        if ms_currentSpeed > ms_gearLimit then
                            ms_limit = ms_currentSpeed - 0.8
                            ms_tempTorque = 0.3 
                        else
                            ms_limit = ms_gearLimit
                            
                            if ms_currentGear > (ms_ideal + 1) then
                                local ms_restricted = Config.LimitiVelocitaMarce[ms_ideal] or 60.0
                                ms_limit = ms_restricted 
                                ms_tempTorque = 0.3
                            end
                        end
                        
                        if ms_currentGear >= 3 and ms_currentSpeed > 10.0 and ms_rpm < 0.22 then
                            ms_engineStress = ms_engineStress + 1
                            if ms_engineStress > 50 then ShakeGameplayCam("VIBRATE_SHAKE", 0.005 * (ms_engineStress/50)) end
                            if ms_engineStress > 200 then
                                SetVehicleEngineHealth(ms_veh, -500.0)
                                SetVehicleEngineOn(ms_veh, false, true, true)
                                ms_engineStress = 0
                            end
                        else
                            if ms_engineStress > 0 then ms_engineStress = ms_engineStress - 1 end
                        end
                    end
                else
                    if ms_vehHealth <= 0 then
                        SetVehicleUndriveable(ms_veh, true)
                        ms_tempTorque = 0.0
                    end
                end
            end 

            ms_cachedTorque = ms_tempTorque
            ms_cachedMaxSpeed = ms_limit

            local shouldSend = false
            if math.abs(ms_currentSpeed - ms_lastSentSpeed) > 0.5 then shouldSend = true end
            if ms_currentGear ~= ms_lastSentGear then shouldSend = true end
            if math.abs(ms_vehHealth - ms_lastSentHealth) > 10.0 then shouldSend = true end
            if GetGameTimer() % 2000 < 150 then shouldSend = true end

            if shouldSend then
                local ms_uiFuel = ms_fuelLevel; if ms_uiFuel < 0 then ms_uiFuel = 0 end
                local ms_uiHealth = ms_vehHealth; if ms_uiHealth < 0 then ms_uiHealth = 0 end

                SendNUIMessage({
                    type = "updateVehicle",
                    speed = ms_currentSpeed,
                    gear = ms_currentGear,
                    fuel = ms_uiFuel,
                    engineHealth = ms_uiHealth,
                    odometer = ms_totalKm,
                    isManual = ms_isManual,
                    showFuel = Config.GestisciBenzina
                })
                
                ms_lastSentSpeed = ms_currentSpeed
                ms_lastSentGear = ms_currentGear
                ms_lastSentHealth = ms_vehHealth
            end

        else
            if ms_inVehicle then
                ms_inVehicle = false
                ms_currentVehicle = nil
                SendNUIMessage({ type = "toggle", show = false })
            end
        end
    end
end)