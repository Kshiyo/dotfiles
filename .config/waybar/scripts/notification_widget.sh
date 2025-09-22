#!/usr/bin/env bash

count=$(qs ipc call notificationHandler getNotificationCount 2>/dev/null || echo 0)
popup_count=$(qs ipc call notificationHandler getPopupCount 2>/dev/null || echo 0)

if [ "$count" -eq 0 ]; then
    echo '{"text":"󰂚","tooltip":"No notifications"}'
else
    if [ "$popup_count" -gt 0 ]; then
        tooltip="$count notifications ($popup_count active)"
    else
        tooltip="$count notifications"
    fi
    echo "{\"text\":\"󱅫 $count\",\"tooltip\":\"$tooltip\"}"
fi
