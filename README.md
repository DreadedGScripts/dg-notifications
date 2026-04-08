<div align="center">

# 🔔 DG Notifications

### Configurable Realtime Notification Framework for FiveM


![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-Commercial-red.svg)
![Framework](https://img.shields.io/badge/framework-QBCore%20%7C%20Qbox%20%7C%20ESX%20%7C%20Standalone-blue.svg)

**Flexible popup notifications for admin alerts, dispatch, EMS, custom RP events, and optional QBCore, Qbox, and ESX replacement**

[Overview](#-overview) • [Installation](#-installation) • [Configuration](#%EF%B8%8F-configuration) • [Events](#-events) • [Exports](#-exports) • [Support](#-support) • [Beta Program](#-beta-program)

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
| **Framework Support** | QBCore, Qbox, ESX, Standalone |

---


## ✨ Features

- Standalone notification framework (not hard-locked to one script)
- Configurable UI position, stack size, lifetime, and sound behavior
- Preset channels for `generic`, `dispatch`, `ems`, `admin`, `waterrescue`, `ambulance`
- Generic payload support with dynamic metrics cards
- Legacy compatibility with `dg-adminmenu` detection event
- Client exports for direct integration from other resources
- Optional QBCore, Qbox, and ESX notification replacement modes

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

    feedFallback = { enabled = false },

    compatibility = {
        enableQBNotifyReplacement = false, -- QBCore
        enableQboxNotifyReplacement = false, -- Qbox
        enableESXNotifyReplacement = false  -- ESX
    },

    presets = {
        generic = { tag = 'Notification', severity = 'low' },
        dispatch = { tag = 'Dispatch', severity = 'medium' },
        ems = { tag = 'EMS', severity = 'medium' },
        admin = { tag = 'Console :: Detects', severity = 'low' },
        waterrescue = { tag = 'Water Rescue', severity = 'medium' },
        ambulance = { tag = 'Ambulance', severity = 'medium' }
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

Example Water Rescue payload:

```lua
TriggerClientEvent('dg-notifications:client:waterrescue', targetId, {
    message = 'Water rescue in progress',
    description = 'AI lifeguard boat dispatched',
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


## 🔁 Framework Replacement Modes

Enable in `config.lua` as needed:

```lua
Config.Notifications.compatibility.enableQBNotifyReplacement = true   -- QBCore
Config.Notifications.compatibility.enableQboxNotifyReplacement = true -- Qbox
Config.Notifications.compatibility.enableESXNotifyReplacement = true  -- ESX
```

When enabled, the corresponding framework's client notification events are mirrored to this UI.
---

## 💬 Support

For questions, bug reports, or suggestions, join our Discord:

**[Dreaded Scripts Discord](https://discord.gg/ZNJ7tJ26Sn)**

You can also reach out directly to the author: `DrahMah`

---

## 🧪 Beta Program

Interested in testing new scripts or features? Join the beta program! Test unreleased features, provide feedback, and help shape future releases. Beta testers get early access and direct support.

**To join:**
- Join the Discord above and PM DrahMah for details.
- Beta testers may receive escrowed or preview versions for live testing.

**[DG AdminMenu Docs & Beta Info](https://github.com/DreadedGScripts/dg-adminmenu-docs)**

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
