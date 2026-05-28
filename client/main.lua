local NotifyConfig = (Config and Config.Notifications) or {}
local UiConfig = NotifyConfig.ui or {}
local DefaultPreset = (NotifyConfig.presets and NotifyConfig.presets.generic) or {}
local DUPLICATE_ALERT_WINDOW_MS = 400
local recentAlerts = {}
local nuiReady = false
local pendingAlerts = {}
local focusGuardQueued = false

local function dbg(message)
    if not NotifyConfig.debug then return end
    print(('[dg-notifications] %s'):format(tostring(message)))
end

local function enforceNonBlockingUi()
    -- Notifications should never capture input or cursor.
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end

local function queueNonBlockingUiGuard()
    if focusGuardQueued then
        return
    end

    focusGuardQueued = true
    CreateThread(function()
        -- Run twice to recover from same-frame focus grabs by other resources.
        enforceNonBlockingUi()
        Wait(0)
        enforceNonBlockingUi()
        focusGuardQueued = false
    end)
end

local function normalizeSeverity(severity)
    local level = tostring(severity or 'low'):lower()
    if level == 'critical' or level == 'high' or level == 'error' then
        return 'CRITICAL'
    elseif level == 'medium' or level == 'warn' or level == 'warning' then
        return 'MEDIUM'
    end
    return 'LOW'
end

local function getTimestamp()
    return string.format('%02d:%02d:%02d', GetClockHours(), GetClockMinutes(), GetClockSeconds())
end

local function asString(value, fallback)
    if value == nil then return tostring(fallback or '') end
    return tostring(value)
end

local function asNumber(value, fallback)
    return tonumber(value) or tonumber(fallback) or 0
end

local function clampNumber(value, minValue, maxValue, fallback)
    local n = tonumber(value)
    if not n then
        n = tonumber(fallback) or minValue
    end
    if n < minValue then n = minValue end
    if n > maxValue then n = maxValue end
    return n
end

local function asBool(value, fallback)
    if type(value) == 'boolean' then
        return value
    end
    if type(value) == 'string' then
        local v = value:lower()
        if v == 'true' or v == '1' then return true end
        if v == 'false' or v == '0' then return false end
    end
    return fallback == true
end

local function resolvePreset(name)
    local presets = NotifyConfig.presets or {}
    return presets[name] or DefaultPreset or {}
end

local function isDuplicateAlert(data)
    if type(data) ~= 'table' then return false end

    local now = GetGameTimer()
    local key = table.concat({
        asString(data.targetId, ''),
        asString(data.playerName, ''),
        asString(data.reason, ''),
        asString(data.score, ''),
        asString(data.threshold, ''),
        asString(data.points, ''),
        asString(data.mainText or data.message or data.title, ''),
        asString(data.subText or data.description, '')
    }, '|')

    local lastTs = recentAlerts[key]
    if lastTs and (now - lastTs) <= DUPLICATE_ALERT_WINDOW_MS then
        return true
    end

    recentAlerts[key] = now
    return false
end

local function feedFallback(message)
    if not (NotifyConfig.feedFallback and NotifyConfig.feedFallback.enabled) then
        return
    end

    -- Native GTA feed toasts are intentionally disabled.
    dbg(('Feed fallback suppressed: %s'):format(asString(message, 'Notification')))
end

local function pushToNui(payload)
    if not nuiReady then
        table.insert(pendingAlerts, payload)
        return
    end

    SendNUIMessage({
        type = 'pushAlert',
        payload = payload
    })
end

local function sendUiConfig()
    if not nuiReady then
        return
    end

    SendNUIMessage({
        type = 'setConfig',
        payload = {
            maxAlerts = asNumber(UiConfig.maxAlerts, 5),
            alertLifetimeMs = asNumber(UiConfig.alertLifetimeMs, 7000),
            soundEnabled = UiConfig.soundEnabled ~= false,
            position = asString(UiConfig.position, 'top-right')
        }
    })
end

local function flushPendingAlerts()
    if not nuiReady then return end
    if #pendingAlerts == 0 then return end

    for i = 1, #pendingAlerts do
        SendNUIMessage({
            type = 'pushAlert',
            payload = pendingAlerts[i]
        })
    end

    pendingAlerts = {}
end

local function buildPayload(data, presetName)
    local incoming = type(data) == 'table' and data or {}
    local preset = resolvePreset(presetName)

    local playerName = asString(incoming.playerName, 'Unknown')
    local targetId = asNumber(incoming.targetId, 0)
    local reason = asString(incoming.reason, 'event')
    local score = asNumber(incoming.score, nil)
    local threshold = asNumber(incoming.threshold, nil)
    local points = asNumber(incoming.points, nil)

    local tag = asString(incoming.tag, preset.tag or NotifyConfig.defaults and NotifyConfig.defaults.tag or 'Notification')
    local mainText = incoming.mainText or incoming.message or incoming.title
    if not mainText then
        mainText = string.format('%s (ID %d) triggered %s', playerName, targetId, reason)
    end

    local subText = incoming.subText or incoming.description
    if not subText then
        subText = NotifyConfig.defaults and NotifyConfig.defaults.subText or ''
    end

    local normalizedSeverity = normalizeSeverity(incoming.severity or preset.severity or NotifyConfig.defaults and NotifyConfig.defaults.severity)
    local theme = asString(incoming.theme, preset.theme or 'generic')
    local delayMs = clampNumber(incoming.delayMs, 0, 8000, preset.delayMs or (NotifyConfig.defaults and NotifyConfig.defaults.delayMs) or 0)
    local fadeInMs = clampNumber(incoming.fadeInMs, 80, 4000, preset.fadeInMs or (NotifyConfig.defaults and NotifyConfig.defaults.fadeInMs) or 260)
    local fadeOutMs = clampNumber(incoming.fadeOutMs, 80, 4000, preset.fadeOutMs or (NotifyConfig.defaults and NotifyConfig.defaults.fadeOutMs) or 220)
    local lifetimeMs = clampNumber(incoming.lifetimeMs, 1000, 60000, preset.lifetimeMs or (NotifyConfig.defaults and NotifyConfig.defaults.lifetimeMs) or UiConfig.alertLifetimeMs or 7000)
    local pulseEnabled = asBool(incoming.pulseEnabled, asBool(preset.pulseEnabled, asBool(NotifyConfig.defaults and NotifyConfig.defaults.pulseEnabled, false)))
    local pulseIntervalMs = clampNumber(incoming.pulseIntervalMs, 0, 5000, preset.pulseIntervalMs or (NotifyConfig.defaults and NotifyConfig.defaults.pulseIntervalMs) or 0)
    local pulseDurationMs = clampNumber(incoming.pulseDurationMs, 80, 2000, preset.pulseDurationMs or (NotifyConfig.defaults and NotifyConfig.defaults.pulseDurationMs) or 180)

    local metrics = {}
    if incoming.metrics and type(incoming.metrics) == 'table' then
        metrics = incoming.metrics
    else
        if incoming.severity ~= nil or presetName == 'admin' then
            table.insert(metrics, { label = 'Severity', value = normalizedSeverity })
        end
        if incoming.score ~= nil and incoming.threshold ~= nil then
            table.insert(metrics, { label = 'Score', value = string.format('%d/%d', score, threshold) })
        end
        if incoming.points ~= nil then
            table.insert(metrics, { label = 'Score Change', value = string.format('+%d', points) })
        end
    end

    return {
        severity = normalizedSeverity,
        tag = tag,
        theme = theme,
        mainText = asString(mainText, ''),
        subText = asString(subText, ''),
        timestamp = asString(incoming.timestamp, getTimestamp()),
        metrics = metrics,
        delayMs = delayMs,
        fadeInMs = fadeInMs,
        fadeOutMs = fadeOutMs,
        lifetimeMs = lifetimeMs,
        pulseEnabled = pulseEnabled,
        pulseIntervalMs = pulseIntervalMs,
        pulseDurationMs = pulseDurationMs
    }
end

local function notify(data, presetName, options)
    if isDuplicateAlert(data) then
        return
    end

    local payload = buildPayload(data, presetName or 'generic')
    local shouldUseFeedFallback = not (type(options) == 'table' and options.skipFeedFallback == true)
    pushToNui(payload)
    if shouldUseFeedFallback then
        feedFallback(payload.mainText)
    end
    queueNonBlockingUiGuard()
    dbg(('Notification emitted [%s]: %s'):format(presetName or 'generic', payload.mainText))
end

RegisterNetEvent('dg-notifications:client:notify', function(data)
    notify(data, 'generic')
end)

RegisterNetEvent('dg-notifications:client:dispatch', function(data)
    notify(data, 'dispatch')
end)

RegisterNetEvent('dg-notifications:client:ems', function(data)
    notify(data, 'ems')
end)

RegisterNetEvent('dg-notifications:client:waterRescue', function(data)
    notify(data, 'waterrescue')
end)

RegisterNetEvent('dg-notifications:client:ambulance', function(data)
    notify(data, 'ambulance')
end)

-- Backward-compatible event used by dg-adminmenu.
RegisterNetEvent('dg-notifications:client:adminDetectionAlert', function(data)
    notify(data, 'admin', { skipFeedFallback = true })
end)

if NotifyConfig.compatibility and NotifyConfig.compatibility.enableQBNotifyReplacement then
    RegisterNetEvent('QBCore:Notify', function(text, notifyType)
        notify({
            tag = 'QBCore',
            message = asString(text, 'Notification'),
            severity = notifyType
        }, 'generic')
    end)
end

exports('Notify', function(data)
    notify(data, 'generic')
end)

exports('Dispatch', function(data)
    notify(data, 'dispatch')
end)

exports('EMS', function(data)
    notify(data, 'ems')
end)

exports('WaterRescue', function(data)
    notify(data, 'waterrescue')
end)

exports('Ambulance', function(data)
    notify(data, 'ambulance')
end)

RegisterNUICallback('dgNotificationsReady', function(_, cb)
    nuiReady = true
    queueNonBlockingUiGuard()
    sendUiConfig()
    flushPendingAlerts()

    if cb then
        cb({ ok = true })
    end
end)

CreateThread(function()
    queueNonBlockingUiGuard()
    -- Keep retrying initial config briefly in case the NUI loads slowly.
    for _ = 1, 15 do
        Wait(500)
        if nuiReady then
            sendUiConfig()
            flushPendingAlerts()
            return
        end
    end
end)

-- Test command: /dgnotifytest [low|medium|critical] [generic|dispatch|ems|waterrescue|ambulance|admin]
RegisterCommand('dgnotifytest', function(_, args)
    local requestedSeverity = tostring(args and args[1] or 'medium'):lower()
    if requestedSeverity ~= 'low' and requestedSeverity ~= 'medium' and requestedSeverity ~= 'critical' then
        requestedSeverity = 'medium'
    end

    local preset = tostring(args and args[2] or 'generic'):lower()
    if preset ~= 'generic' and preset ~= 'dispatch' and preset ~= 'ems' and preset ~= 'waterrescue' and preset ~= 'ambulance' and preset ~= 'admin' then
        preset = 'generic'
    end

    notify({
        targetId = GetPlayerServerId(PlayerId()) or 0,
        playerName = GetPlayerName(PlayerId()) or 'Test Player',
        reason = 'test_notification_command',
        score = 7,
        threshold = 10,
        points = requestedSeverity == 'critical' and 3 or (requestedSeverity == 'medium' and 2 or 1),
        severity = requestedSeverity,
        mainText = ('%s preset test notification'):format(preset:upper()),
        subText = 'This is a preview for configured layout, sound, and style.'
    }, preset)
end, false)
