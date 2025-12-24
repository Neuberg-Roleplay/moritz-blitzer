ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local function calcFine(speedKM, maxSpeed, base, p10, p20, p30)
  local fine = base
  if speedKM >= maxSpeed + 30 then
    fine = fine + p30
  elseif speedKM >= maxSpeed + 20 then
    fine = fine + p20
  elseif speedKM >= maxSpeed + 10 then
    fine = fine + p10
  end
  return fine
end

local function getSharedAccount(name)
  local result = nil
  TriggerEvent('esx_addonaccount:getSharedAccount', name, function(account)
    result = account
  end)
  return result
end

local function takeFromPlayerBank(xPlayer, amount)
  local bank = xPlayer.getAccount('bank')
  if not bank or (bank.money or 0) < amount then
    return false
  end
  xPlayer.removeAccountMoney('bank', amount)
  return true
end

local function addToTargetSociety(amount)
  local accName = Config.BillingSocietyAccount
  if not accName or accName == '' then return false end

  local account = getSharedAccount(accName)
  if not account then return false end

  account.addMoney(amount)
  return true
end

RegisterNetEvent('moritz_blitzer:payFine', function(payload)
  local src = source
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then return end

  local speedKM  = tonumber(payload and payload.speedKM) or 0.0
  local maxSpeed = tonumber(payload and payload.maxSpeed) or 0.0
  local base     = tonumber(payload and payload.fineBase) or 0
  local p10      = tonumber(payload and payload.plus10) or 0
  local p20      = tonumber(payload and payload.plus20) or 0
  local p30      = tonumber(payload and payload.plus30) or 0
  local zoneName = tostring(payload and payload.zoneName or 'Zone')

  local fine = calcFine(speedKM, maxSpeed, base, p10, p20, p30)

  -- NUR Bank vom Spieler
  local paid = takeFromPlayerBank(xPlayer, fine)
  if not paid then
    -- Optional: Spieler informieren
    -- TriggerClientEvent('esx:showNotification', src, ('Blitzer: Nicht genug Geld auf der Bank (%d$)'):format(fine))
    return
  end

  -- Kohle geht an Stadtkasse / Ziel-Society
  if Config.UseBilling then
    addToTargetSociety(fine)
  end

  -- Optional Debug
  -- print(('[moritz-blitzer] %s geblitzt (%s): %dkm/h Limit %d | Strafe %d -> %s'):format(
  --   xPlayer.getName(), zoneName, math.floor(speedKM), math.floor(maxSpeed), fine, tostring(Config.BillingSocietyAccount)
  -- ))
end)
