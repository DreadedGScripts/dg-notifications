# dg-notifications

Configurable realtime notification system for FiveM.

Use it for:
- admin alerts
- dispatch calls
- EMS callouts
- custom roleplay events
- optional QBCore `QBCore:Notify` replacement mode

## Overview

| Property | Value |
|---|---|
| Resource | `dg-notifications` |
| Version | `1.0.0` |
| Game | FiveM (`cerulean`) |
| Type | Standalone NUI + Client API |

## Features

- Standalone (no hard dependency on `dg-adminmenu`)
- Config-driven UI layout, sound, stack size, and duration
- Generic notification payload support
- Preset channels: `generic`, `dispatch`, `ems`, `admin`
- Backward-compatible support for `dg-adminmenu` event:
	- `dg-notifications:client:adminDetectionAlert`
- Client exports for direct script integration
- Optional QBCore compatibility mode (`QBCore:Notify` hook)
- Native feed fallback for resilience

## Installation

1. Place folder in your resources (example: `resources/[dgscripts]/dg-notifications`)
2. Ensure in server.cfg:

```cfg
ensure dg-notifications
```

If used with dg-adminmenu:

```cfg
ensure dg-adminmenu
ensure dg-notifications
```

## Configuration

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

## Events

### Generic

`dg-notifications:client:notify`

### Dispatch preset

`dg-notifications:client:dispatch`

### EMS preset

`dg-notifications:client:ems`

### Legacy adminmenu compatibility

`dg-notifications:client:adminDetectionAlert`

All events accept a table payload.

## Payload Format

| Field | Type | Required | Notes |
|---|---|---|---|
| `message` or `mainText` | string | Recommended | Main line |
| `description` or `subText` | string | No | Secondary line |
| `tag` | string | No | Header tag override |
| `severity` | string | No | `low`, `medium`, `critical` |
| `timestamp` | string | No | Custom time label |
| `metrics` | table[] | No | `{ label = 'X', value = 'Y' }` cards |
| `title` | string | No | Alternative main text |
| `reason`, `score`, `threshold`, `points` | mixed | No | Used by admin-style payloads |

Example (dispatch):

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

Example (EMS):

```lua
TriggerClientEvent('dg-notifications:client:ems', targetId, {
	message = 'Medical assistance requested',
	description = 'Patient unconscious at MRPD garage',
	severity = 'medium'
})
```

## Exports

Client exports:

```lua
exports['dg-notifications']:Notify(payload)
exports['dg-notifications']:Dispatch(payload)
exports['dg-notifications']:EMS(payload)
```

## QBCore Replacement Mode

Enable in `config.lua`:

```lua
Config.Notifications.compatibility.enableQBNotifyReplacement = true
```

When enabled, `QBCore:Notify` client events are mirrored into dg-notifications UI.

## Test Command

```txt
/dgnotifytest
/dgnotifytest low
/dgnotifytest critical dispatch
/dgnotifytest medium ems
```

## Troubleshooting

- No popup:
	- ensure the resource is started
	- verify your event name and payload table
- No sound:
	- interact once with UI/game (browser audio policy)
	- confirm `Config.Notifications.ui.soundEnabled = true`
- Too many alerts:
	- reduce `maxAlerts` and/or `alertLifetimeMs`
