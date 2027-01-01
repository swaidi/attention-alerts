# Attention alerts for Claude

Claude finishes a task, or needs your answer, and you don't notice. This skill finds out why and helps you fix it.

## What it does

1. Checks Claude's alert settings and offers to turn on the taskbar flash.
2. Sends a test pop-up.
3. Looks for causes such as Do Not Disturb, or pop-ups that vanish too fast.
4. Offers an alert hook if you use Claude Code in a terminal.
5. Offers a rule that tells Claude to ask you before any step that needs a password.

It is told to ask before changing anything. The included scripts only read settings and send a test pop-up.

## Install

In Claude Code:

```
/plugin marketplace add swaidi/attention-alerts
/plugin install attention-alerts@swaidi-plugins
```

## Use

Say "Claude doesn't alert me when it's done", or type:

```
/attention-alerts:attention-alerts
```

## What has been tested

| System | Status |
|---|---|
| Linux, KDE Plasma 6 | Check script tested |
| Linux, GNOME | Not tested |
| macOS | Not tested |
| Windows | Not tested |

Other Linux desktops get the test pop-up, but you check their settings by hand.

## Limits

- The desktop app's alerts show only while Claude is not the window you are using.
- The password rule is an instruction to Claude, not a guarantee.

## Licence

MIT
