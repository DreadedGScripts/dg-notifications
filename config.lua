Config = Config or {}

Config.Notifications = {
    debug = false,

    ui = {
        maxAlerts = 5,
        alertLifetimeMs = 7000,
        soundEnabled = true,
        position = 'top-right' -- top-right | top-left | bottom-right | bottom-left
    },

    feedFallback = {
        enabled = false
    },

    compatibility = {
        enableQBNotifyReplacement = false
    },

    defaults = {
        tag = 'Notification',
        mainText = 'New notification',
        subText = '',
        severity = 'low',
        delayMs = 0,
        fadeInMs = 260,
        fadeOutMs = 220,
        pulseEnabled = false,
        pulseIntervalMs = 0,
        pulseDurationMs = 180
    },

    presets = {
        generic = {
            tag = 'Notification',
            severity = 'low',
            theme = 'generic',
            delayMs = 0,
            fadeInMs = 260,
            fadeOutMs = 220,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 180
        },
        dispatch = {
            tag = 'Dispatch',
            severity = 'medium',
            theme = 'dispatch',
            delayMs = 0,
            fadeInMs = 220,
            fadeOutMs = 220,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 160
        },
        ems = {
            tag = 'EMS',
            severity = 'medium',
            theme = 'ems',
            delayMs = 0,
            fadeInMs = 220,
            fadeOutMs = 220,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 180
        },
        waterrescue = {
            tag = 'Water Rescue',
            severity = 'medium',
            theme = 'waterrescue',
            delayMs = 0,
            fadeInMs = 220,
            fadeOutMs = 220,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 190
        },
        ambulance = {
            tag = 'Ambulance',
            severity = 'medium',
            theme = 'ambulance',
            delayMs = 0,
            fadeInMs = 200,
            fadeOutMs = 220,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 180
        },
        admin = {
            tag = 'Console :: Detects',
            severity = 'low',
            theme = 'admin',
            delayMs = 0,
            fadeInMs = 180,
            fadeOutMs = 200,
            pulseEnabled = false,
            pulseIntervalMs = 0,
            pulseDurationMs = 140
        }
    }
}
