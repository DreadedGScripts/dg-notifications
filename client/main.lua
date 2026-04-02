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
    local tag = data.tag and tostring(data.tag) or nil
    local mainText = data.mainText and tostring(data.mainText) or nil
    local subText = data.subText and tostring(data.subText) or nil

    local timestamp = string.format('%02d:%02d:%02d', GetClockHours(), GetClockMinutes(), GetClockSeconds())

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
            timestamp = timestamp,
            tag = tag,
            mainText = mainText,
            subText = subText
        }
    })

    -- Fallback: always show a native feed line in case NUI is unavailable for a client.
    local feedMessage = string.format(
        'Score Update: %s (+%d) | %d/%d',
        reason,
        points,
        score,
        threshold
    )
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(feedMessage)
    EndTextCommandThefeedPostTicker(false, true)
end

RegisterNetEvent('dg-notifications:client:adminDetectionAlert', function(data)
    if type(data) ~= 'table' then
        return
    end

    showDetectionPopup(data)
end)

-- Test command: /dgnotifytest [low|medium|critical]
RegisterCommand('dgnotifytest', function(_, args)
    local requestedSeverity = tostring(args and args[1] or 'medium'):lower()
    if requestedSeverity ~= 'low' and requestedSeverity ~= 'medium' and requestedSeverity ~= 'critical' then
        requestedSeverity = 'medium'
    end

    showDetectionPopup({
        targetId = GetPlayerServerId(PlayerId()) or 0,
        playerName = GetPlayerName(PlayerId()) or 'Test Player',
        reason = 'test_notification_command',
        score = 7,
        threshold = 10,
        points = requestedSeverity == 'critical' and 3 or (requestedSeverity == 'medium' and 2 or 1),
        severity = requestedSeverity
    })
end, false)
