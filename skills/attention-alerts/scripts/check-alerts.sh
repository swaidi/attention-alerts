#!/usr/bin/env bash
# Reports desktop notification settings. Changes nothing.
# Usage: check-alerts.sh [--test]   (--test also sends one pop-up)
set -u

send_test=false
case "${1:-}" in
  "") ;;
  --test) send_test=true ;;
  *) echo "Usage: $0 [--test]" >&2; exit 2 ;;
esac

title="Claude test alert"
body="If you can see this, pop-ups work."
have() { command -v "$1" >/dev/null 2>&1; }

check_kde() {
  local rc="${XDG_CONFIG_HOME:-$HOME/.config}/plasmanotifyrc" inhibited timeout=""
  if have gdbus; then
    inhibited=$(gdbus call --session --dest org.freedesktop.Notifications \
      --object-path /org/freedesktop/Notifications \
      --method org.freedesktop.DBus.Properties.Get \
      org.freedesktop.Notifications Inhibited 2>/dev/null)
    case "$inhibited" in
      *true*) echo "do_not_disturb: on" ;;
      *false*) echo "do_not_disturb: off" ;;
      *) echo "do_not_disturb: unknown" ;;
    esac
  else
    echo "do_not_disturb: unknown (gdbus not found)"
  fi
  have kreadconfig6 && timeout=$(kreadconfig6 --file plasmanotifyrc --group Notifications --key PopupTimeout)
  echo "popup_time_ms: ${timeout:-not set (KDE default is 5000)}"
  echo "claude_app_settings:"
  if [ -r "$rc" ]; then
    awk '/^\[/ { show = (tolower($0) ~ /claude/) } show && NF { print "  " $0; n++ }
         END { if (!n) print "  none" }' "$rc"
  else
    echo "  none"
  fi
}

check_gnome() {
  local schema=org.gnome.desktop.notifications banners app
  have gsettings || { echo "gsettings not found"; return; }
  banners=$(gsettings get "$schema" show-banners 2>/dev/null)
  case "$banners" in
    true) echo "do_not_disturb: off" ;;
    false) echo "do_not_disturb: on" ;;
    *) echo "do_not_disturb: unknown" ;;
  esac
  echo "claude_app_settings:"
  for app in $(gsettings get "$schema" application-children 2>/dev/null | grep -oiE "[a-z0-9-]*claude[a-z0-9-]*"); do
    for key in enable show-banners; do
      echo "  $app $key: $(gsettings get "$schema.application:/org/gnome/desktop/notifications/application/$app/" "$key" 2>/dev/null)"
    done
  done
}

case "$(uname -s)" in
  Linux)
    desktop="${XDG_CURRENT_DESKTOP:-unknown}"
    echo "system: Linux"
    echo "desktop: $desktop"
    case "$desktop" in
      *KDE*) check_kde ;;
      *GNOME*) check_gnome ;;
      *) echo "do_not_disturb: unknown (check this desktop's notification settings by hand)" ;;
    esac
    if $send_test; then
      if have notify-send; then
        notify-send -a "Claude test" "$title" "$body"
        echo "test_popup: exit=$?"
      else
        echo "test_popup: not sent (notify-send is missing; it is often in the libnotify-bin or libnotify package)"
      fi
    fi
    ;;
  Darwin)
    echo "system: macOS"
    echo "do_not_disturb: unknown (check Focus and System Settings > Notifications > Claude by hand)"
    if $send_test; then
      osascript -e "display notification \"$body\" with title \"$title\""
      echo "test_popup: exit=$?"
    fi
    ;;
  *)
    echo "Unsupported system: $(uname -s). On Windows use test-alert.ps1." >&2
    exit 1
    ;;
esac
