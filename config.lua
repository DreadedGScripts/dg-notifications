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
        enabled = true
    },

    compatibility = {
        enableQBNotifyReplacement = false
    },

    defaults = {
        tag = 'Notification',
        mainText = 'New notification',
        subText = '',
        severity = 'low'
    },

    presets = {
        generic = {
            tag = 'Notification',
            severity = 'low',
            theme = 'generic'
        },
        dispatch = {
            tag = 'Dispatch',
            severity = 'medium',
            theme = 'dispatch'
        },
        ems = {
            tag = 'EMS',
            severity = 'medium',
            theme = 'ems'
        },
        admin = {
            tag = 'Console :: Detects',
            severity = 'low',
            theme = 'admin'
        }
    }
}
