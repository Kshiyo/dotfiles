#!/usr/bin/env bash

# Check if running
if pgrep -f scroll_tick.py > /dev/null; then
  pkill -f scroll_tick.py
else
  nohup nix-shell -p "python3.withPackages (ps: [ ps.evdev ])" --run "/home/kshiyo/scroll_tick.py" >/dev/null 2>&1 &
fi