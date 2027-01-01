---
name: attention-alerts
description: Fix missing Claude alerts. Use when the user says Claude finished or needed input without telling them, "Claude doesn't notify me", "no notification when a task is done", "Claude was waiting for my password", or wants a pop-up, sound or taskbar flash when Claude needs attention. Covers the Claude desktop app and Claude Code in a terminal.
---

# Attention alerts for Claude

Find out why the user misses Claude's alerts, then fix it with as few changes as possible.

## Rules

- Checking is read-only. Before changing anything, list the changes you propose and wait for a yes. One yes may cover the whole list.
- Explain in plain words, easiest fix first.
- `exit=0` from a test pop-up means it was sent, not that it was seen. Ask the user whether they saw it.
- Never ask the user to type a password in the chat.

## 1. Check Claude's own settings

**Desktop app:** if a settings tool such as `get_settings` is available (it may need loading with ToolSearch), read these keys:

| Key | Want |
|---|---|
| `task_complete_notifications` | `banner` or unset (banner is the default) |
| `question_notifications` | `banner` or unset |
| `permission_request_notifications` | `banner` or unset |
| `draw_attention_on_notifications` | `true` (flashes the taskbar button or bounces the Dock icon) |
| `notification_sound` | `system`, if they want a sound |

Without that tool, send the user to Settings → Notifications in the app.

These alerts show only while Claude is not the focused window. Say so, because it often explains a "missing" alert.

**Terminal:** read `~/.claude/settings.json` for an existing `Notification` or `Stop` hook. See step 4 if there is none.

## 2. Check the computer

Linux and macOS:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/check-alerts.sh" --test
```

Windows:

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/test-alert.ps1"
```

Leave out `--test` to check without sending a pop-up. Over SSH, in a container or in a cloud session, a pop-up can't reach the user's screen: say so and skip this step.

## 3. Match the cause

| Finding | Likely cause | Fix |
|---|---|---|
| Do Not Disturb or Focus is on | The system hides pop-ups | Turn it off, or allow Claude through it |
| Claude is blocked in system settings | Alerts are off for this app | Allow Claude in the system's notification settings |
| Test pop-up seen, Claude's are missed | They vanish too fast, or Claude was focused | Show pop-ups for longer, check notification history, turn on the flash |
| Test pop-up not seen | The problem is the system, not Claude | Fix system notifications first |
| Claude sat at a password prompt | It looked like a command still running | Add the rule in step 5 |

Report only what you found. If nothing is blocked, say that.

## 4. Terminal only: add an alert hook

With the user's OK, merge this into `~/.claude/settings.json`. Keep every existing hook and setting, and check the file is still valid JSON afterwards.

```json
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          { "type": "command", "command": "notify-send 'Claude Code' 'Claude needs your attention'" }
        ]
      }
    ]
  }
}
```

On macOS use this command instead: `osascript -e 'display notification "Claude needs your attention" with title "Claude Code"'`

Don't add it for someone who only uses the desktop app: they would get two alerts.

## 5. Optional: password rule

With the user's OK, add this to `~/.claude/CLAUDE.md`, unless a similar rule is already there:

```markdown
## Ask me before any password step
Before running anything that will ask for a password (such as `sudo`), **stop and ask me first**, using the question tool if you have it, so I get an alert. Say what the step does and why it needs the password. Never leave a command waiting for a password in the background, and never ask me to type a password in the chat.
```

Tell the user this is an instruction, not a guarantee, and that new sessions pick it up.

## 6. Finish

Say what was wrong, what you changed and how to undo it. Then suggest a real test: give Claude a small task, switch to another window and watch for the alert.
