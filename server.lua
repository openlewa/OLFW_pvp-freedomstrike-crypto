local Config = require 'config'
local lastRewardAt = {}

local function toSourceList(payload)
    local out = {}

    local function push(value)
        local src = tonumber(value)
        if src and src > 0 then
            out[#out + 1] = src
        end
    end

    if type(payload) == 'number' or type(payload) == 'string' then
        push(payload)
        return out
    end

    if type(payload) ~= 'table' then
        return out
    end

    if payload.winner then push(payload.winner) end
    if payload.source then push(payload.source) end
    if payload.player then push(payload.player) end

    if type(payload.winners) == 'table' then
        for i = 1, #payload.winners do
            push(payload.winners[i])
        end
    end

    if type(payload.players) == 'table' then
        for i = 1, #payload.players do
            push(payload.players[i])
        end
    end

    for _, value in pairs(payload) do
        if type(value) == 'number' or type(value) == 'string' then
            push(value)
        end
    end

    return out
end

local function rewardWinner(src)
    local player = exports['nd-pvp-bridge']:GetPlayer(src)
    if not player then return end

    local now = GetGameTimer()
    local last = lastRewardAt[src] or 0
    if now - last < Config.PlayerCooldownMs then
        return
    end
    lastRewardAt[src] = now

    player.addMoney(Config.RewardAccount or 'bank', Config.RewardPerWin, Config.RewardReason)
    if Config.Notify then
        exports['nd-pvp-bridge']:Notify(src, ('Freedom Strike Sieg: +$%d Bank'):format(Config.RewardPerWin), 'success')
    end
end

local function handleWinPayload(payload)
    if not Config.Enabled then return end
    local winners = toSourceList(payload)
    if #winners == 0 then return end

    local dedupe = {}
    for i = 1, #winners do
        local src = winners[i]
        if not dedupe[src] then
            dedupe[src] = true
            rewardWinner(src)
        end
    end
end

local function handleVarargsPayload(payload, ...)
    local merged = {}
    if type(payload) == 'table' then
        merged = payload
    else
        merged = { winner = payload }
    end

    local extraCount = select('#', ...)
    if extraCount > 0 then
        merged.winners = merged.winners or {}
        for i = 1, extraCount do
            merged.winners[#merged.winners + 1] = select(i, ...)
        end
    end

    handleWinPayload(merged)
end

if Config.Enabled then
    for i = 1, #Config.WinEvents do
        RegisterNetEvent(Config.WinEvents[i], function(payload, ...)
            handleVarargsPayload(payload, ...)
        end)
    end
end

RegisterCommand('fscryptowin', function(source, args)
    if not Config.Enabled then return end
    local target = tonumber(args[1]) or source
    if target and target > 0 then
        rewardWinner(target)
    end
end, true)

exports('RewardWinner', rewardWinner)
exports('RewardWinners', function(payload)
    handleVarargsPayload(payload)
end)

AddEventHandler('playerDropped', function()
    lastRewardAt[source] = nil
end)
