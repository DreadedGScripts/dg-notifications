<div align="center">

# 🔔 DG Notifications

### Configurable Realtime Notification Framework for FiveM

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-Commercial-red.svg)
![Type](https://img.shields.io/badge/type-Standalone%20NUI-green.svg)

**Flexible popup notifications for admin alerts, dispatch, EMS, custom RP events, and optional QBCore replacement**

[Overview](#-overview) • [Installation](#-installation) • [Configuration](#%EF%B8%8F-configuration) • [Events](#-events) • [Exports](#-exports)

---

</div>

## 📋 Overview

**DG Notifications** is a standalone client notification system with configurable layouts, severity styles, sounds, and payload-driven content rendering.

| Property | Value |
|----------|-------|
| **Resource Name** | `dg-notifications` |
| **Version** | `1.0.0` |
| **Game** | FiveM (`cerulean`) |
| **Type** | Standalone NUI + Client API |

---

## ✨ Features

- Standalone notification framework (not hard-locked to one script)
- Configurable UI position, stack size, lifetime, and sound behavior
- Preset channels for `generic`, `dispatch`, `ems`, and `admin`
- Generic payload support with dynamic metrics cards
- Legacy compatibility with `dg-adminmenu` detection event
- Client exports for direct integration from other resources
- Optional QBCore `QBCore:Notify` replacement mode

---

## 📦 Installation

```cfg
ensure dg-notifications
```

If used with dg-adminmenu:

```cfg
ensure dg-adminmenu
ensure dg-notifications
```

---

## ⚙️ Configuration

Edit `config.lua`:

```lua
Config.Notifications = {
    ui = {
        maxAlerts = 5,
        alertLifetimeMs = 7000,
        soundEnabled = true,
        position = 'top-right' -- top-right | top-left | bottom-right | bottom-left
    },

    feedFallback = { enabled = true },

    compatibility = {
        enableQBNotifyReplacement = false
    },

    presets = {
        generic = { tag = 'Notification', severity = 'low' },
        dispatch = { tag = 'Dispatch', severity = 'medium' },
        ems = { tag = 'EMS', severity = 'medium' },
        admin = { tag = 'Console :: Detects', severity = 'low' }
    }
}
```

---

## 📡 Events

| Event | Purpose |
|-------|---------|
| `dg-notifications:client:notify` | Generic notification channel |
| `dg-notifications:client:dispatch` | Dispatch preset channel |
| `dg-notifications:client:ems` | EMS preset channel |
| `dg-notifications:client:adminDetectionAlert` | Legacy dg-adminmenu compatibility |

All events accept a payload table.

### Payload Fields

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `message` or `mainText` | string | Recommended | Main line |
| `description` or `subText` | string | No | Secondary line |
| `tag` | string | No | Header tag override |
| `severity` | string | No | `low`, `medium`, `critical` |
| `timestamp` | string | No | Custom time label |
| `metrics` | table[] | No | `{ label = 'X', value = 'Y' }` cards |
| `title` | string | No | Alternate main text |
| `reason`, `score`, `threshold`, `points` | mixed | No | Useful for admin detection payloads |

Example dispatch payload:

```lua
TriggerClientEvent('dg-notifications:client:dispatch', targetId, {
    message = '10-13 Officer down near Legion Square',
    description = 'Units requested immediately',
    severity = 'critical',
    metrics = {
        { label = 'Code', value = '10-13' },
        { label = 'Zone', value = 'Legion' },
        { label = 'Priority', value = 'High' }
    }
})
```

Example EMS payload:

```lua
TriggerClientEvent('dg-notifications:client:ems', targetId, {
    message = 'Medical assistance requested',
    description = 'Patient unconscious at MRPD garage',
    severity = 'medium'
})
```

---

## 📤 Exports

Client exports:

```lua
exports['dg-notifications']:Notify(payload)
exports['dg-notifications']:Dispatch(payload)
exports['dg-notifications']:EMS(payload)
```

---

## 🔁 QBCore Replacement Mode

Enable in `config.lua`:

```lua
Config.Notifications.compatibility.enableQBNotifyReplacement = true
```

When enabled, `QBCore:Notify` client events are mirrored to this UI.

---

## 🧪 Test Command

```txt
/dgnotifytest
/dgnotifytest low
/dgnotifytest critical dispatch
/dgnotifytest medium ems
```

---

## 🛠️ Troubleshooting

- No popup:
  - verify resource is started
  - verify event name and payload table
- No sound:
  - interact once with UI/game (browser audio policy)
  - verify `Config.Notifications.ui.soundEnabled = true`
- Too many notifications:
  - reduce `maxAlerts` and/or `alertLifetimeMs`
