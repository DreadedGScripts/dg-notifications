# dg-notifications

Real-time popup notification companion for dg-adminmenu.

`dg-notifications` listens for detection/score events and renders a themed NUI alert stack for admins and affected players.

## Overview

| Property | Value |
|---|---|
| Resource | `dg-notifications` |
| Version | `1.0.0` |
| Game | FiveM (`cerulean`) |
| Dependency | `dg-adminmenu` |
| UI | NUI (`html/index.html`) |

## Features

- Styled alert cards that match the dg-adminmenu visual theme
- Severity-aware presentation (`LOW`, `MEDIUM`, `CRITICAL`)
- Alert metrics: score, threshold, and score delta
- Themed WebAudio chime per severity
- Automatic stack limit (max 4 alerts) and timed dismiss
- Native GTA feed fallback message if NUI is unavailable
- Built-in local test command (`/dgnotifytest`)

## Requirements

- `dg-adminmenu` (required)

`fxmanifest.lua` already declares this dependency:

```lua
dependencies {
		'dg-adminmenu'
}
```

## Installation

1. Place folder as `resources/[dgscripts]/dg-notifications`
2. Ensure resources in this order:

```cfg
ensure dg-adminmenu
ensure dg-notifications
```

3. Restart resources:

```cfg
restart dg-adminmenu
restart dg-notifications
```

## Event Contract

### Client Event Listener

`dg-notifications:client:adminDetectionAlert`

This event expects a table payload.

Supported payload fields:

| Field | Type | Notes |
|---|---|---|
| `targetId` | number | Server ID of detected player |
| `playerName` | string | Display name |
| `reason` | string | Detection reason/event label |
| `score` | number | Current score |
| `threshold` | number | Threshold value |
| `points` | number | Increment from this event |
| `severity` | string | `low`, `medium`, or `critical` |
| `tag` | string | Optional top label override |
| `mainText` | string | Optional custom primary text |
| `subText` | string | Optional custom secondary text |

Example server trigger:

```lua
TriggerClientEvent('dg-notifications:client:adminDetectionAlert', adminId, {
		targetId = playerId,
		playerName = playerName,
		reason = 'rapid_health_gain',
		score = 7,
		threshold = 10,
		points = 2,
		severity = 'medium'
})
```

## Test Command

Use in-game to validate UI/sound:

```txt
/dgnotifytest
/dgnotifytest low
/dgnotifytest medium
/dgnotifytest critical
```

## File Layout

```txt
dg-notifications/
	fxmanifest.lua
	client/main.lua
	html/
		index.html
		style.css
		app.js
```

## Troubleshooting

- No popup appears:
	- Verify `ensure dg-notifications` is after `ensure dg-adminmenu`
	- Confirm event is being triggered from server code
- Sound not playing:
	- Interact once with NUI (browser audio policies can block autoplay)
- Resource dependency error:
	- Ensure `dg-adminmenu` is started before `dg-notifications`

## Notes

- This resource is intentionally lightweight and client-only.
- Server detection logic and event publishing live in `dg-adminmenu`.
