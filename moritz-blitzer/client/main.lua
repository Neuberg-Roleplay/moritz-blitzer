local ESX = nil
local PlayerData = {}
local inCooldown = false

local spawnedProps = {}
local propsSpawned = false

-- ======================
-- ESX Init
-- ======================
CreateThread(function()
  while ESX == nil do
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    Wait(0)
  end
  PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
  PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob', function(job)
  PlayerData.job = job
end)

local function isIgnoredJob()
  local jobName = (PlayerData.job and PlayerData.job.name) or nil
  return jobName and Config.IgnoreJobs[jobName] == true
end

-- ======================
-- UI Helpers
-- ======================
local function notify(msg)
  if ESX and ESX.ShowNotification then
    ESX.ShowNotification(msg)
  else
    TriggerEvent('chat:addMessage', { args = { 'moritz-blitzer', msg } })
  end
end

local function flash()
  if not Config.UseFlash then return end
  SendNUIMessage({ type = 'flash', state = true })
  Wait(Config.FlashDurationMs)
  SendNUIMessage({ type = 'flash', state = false })
end

local function playSound()
  if not Config.UseSound then return end
  SendNUIMessage({ type = 'sound' })
end

-- ======================
-- Prop Spawn (für alle vector4 cams in allen Zonen)
-- ======================
local function spawnBlitzerProps()
  if propsSpawned then return end
  if not Config.BlitzerProp or not Config.BlitzerProp.enabled then return end

  local modelHash = GetHashKey(Config.BlitzerProp.model)
  RequestModel(modelHash)
  while not HasModelLoaded(modelHash) do Wait(0) end

  for _, zone in ipairs(Config.Zones) do
    for _, cam in ipairs(zone.cameras) do
      local x, y, z, h = cam.x, cam.y, cam.z, cam.w

      local obj = CreateObjectNoOffset(
        modelHash,
        x, y, z + (Config.BlitzerProp.zOffset or 0.0),
        false, false, false
      )

      if obj and obj ~= 0 then
        SetEntityHeading(obj, h or 0.0) -- egal, aber vorhanden
        SetEntityAsMissionEntity(obj, true, false)
        SetEntityInvincible(obj, true)
        SetEntityProofs(obj, true, true, true, true, true, true, true, true)

        if Config.BlitzerProp.freeze ~= false then
          FreezeEntityPosition(obj, true)
        end

        table.insert(spawnedProps, obj)
      end
    end
  end

  SetModelAsNoLongerNeeded(modelHash)
  propsSpawned = true
end

CreateThread(function()
  Wait(1500) -- bisschen warten bis map/stream ready ist
  spawnBlitzerProps()
end)

AddEventHandler('onResourceStop', function(res)
  if res ~= GetCurrentResourceName() then return end
  for _, obj in ipairs(spawnedProps) do
    if DoesEntityExist(obj) then
      DeleteEntity(obj)
    end
  end
end)

-- ======================
-- Core Logic
-- ======================
local function getVehicleIfDriver(ped)
  if not IsPedInAnyVehicle(ped, false) then return nil end
  local veh = GetVehiclePedIsIn(ped, false)
  if GetPedInVehicleSeat(veh, -1) ~= ped then return nil end
  return veh
end

CreateThread(function()
  while true do
    local sleep = 250
    local ped = PlayerPedId()

    -- Ignorieren: Police/Justiz
    if not inCooldown and not isIgnoredJob() then
      local veh = getVehicleIfDriver(ped)
      if veh then
        local coords = GetEntityCoords(ped)
        local speedKM = GetEntitySpeed(ped) * 3.6

        for _, zone in ipairs(Config.Zones) do
          for _, cam in ipairs(zone.cameras) do
            local dist = #(coords - vector3(cam.x, cam.y, cam.z))
            if dist <= Config.TriggerDistance then
              sleep = 0

              if speedKM > zone.maxSpeed then
                inCooldown = true

                playSound()
                flash()

                notify(('Du wurdest geblitzt! Zone: ~b~%s~s~ | Speed: ~y~%d km/h~s~ | Limit: ~g~%d~s~'):format(
                  zone.name, math.floor(speedKM), math.floor(zone.maxSpeed)
                ))

                TriggerServerEvent('moritz_blitzer:payFine', {
                  speedKM  = speedKM,
                  maxSpeed = zone.maxSpeed,
                  fineBase = zone.fineBase,
                  plus10   = zone.plus10,
                  plus20   = zone.plus20,
                  plus30   = zone.plus30,
                  zoneName = zone.name
                })

                Wait(Config.CooldownMs)
                inCooldown = false
              end

              break
            end
          end
        end
      end
    end

    Wait(sleep)
  end
end)
