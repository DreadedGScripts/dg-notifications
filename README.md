# dg-notifications

Popup alert resource for dg-adminmenu detections.

## What it does

- Listens for `dg-notifications:client:adminDetectionAlert`
- Shows a themed NUI popup card stack to admins (matching dg-adminmenu style)
- Includes severity, player, reason, score, and points delta
- Plays a short alert sound

## Integration

This resource is triggered by dg-adminmenu server detection flow.

## Install

1. Ensure folder is in your resources path as `dg-notifications`.
2. Add to your server config after dg-adminmenu:

```cfg
ensure dg-adminmenu
ensure dg-notifications
```
