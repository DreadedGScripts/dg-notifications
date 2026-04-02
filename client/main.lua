local function severityLabel(severity)
    local level = tostring(severity or 'low'):lower()
    if level == 'critical' then
        return 'CRITICAL'
    elseif level == 'medium' then
        return 'MEDIUM'
    end
    return 'LOW'
end

local function showDetectionPopup(data)
    local targetId = tonumber(data.targetId) or 0
    local playerName = tostring(data.playerName or 'Unknown')
    local reason = tostring(data.reason or 'detection')
    local score = tonumber(data.score) or 0
    local threshold = tonumber(data.threshold) or 0
    local severity = severityLabel(data.severity)
    local points = tonumber(data.points) or 0

    SendNUIMessage({
        type = 'pushAlert',
        payload = {
            severity = severity,
            playerName = playerName,
            targetId = targetId,
            reason = reason,
            score = score,
            threshold = threshold,
            points = points,
            timestamp = os.date('%H:%M:%S')
        }
    })

    PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', false)
end

RegisterNetEvent('dg-notifications:client:adminDetectionAlert', function(data)
    if type(data) ~= 'table' then
        return
    end

    showDetectionPopup(data)
end)
