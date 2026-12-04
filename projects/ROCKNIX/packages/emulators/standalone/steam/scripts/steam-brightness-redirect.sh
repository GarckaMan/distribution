#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

# Steam writes the brightness slider value to the first backlight device in
# /sys/class/backlight. On a device with more than one panel that is not
# necessarily the panel the game is shown on, so the slider appears to do
# nothing. Redirect the value to the other panels and hold the one Steam
# writes at the brightness it had when the session started.

set -u

shopt -s nullglob
devices=(/sys/class/backlight/*)
[ "${#devices[@]}" -gt 1 ] || exit 0

first="${devices[0]}"
held=$(cat "${first}/brightness" 2>/dev/null) || exit 0

previous="${held}"

while :; do
  current=$(cat "${first}/brightness" 2>/dev/null)
  maximum=$(cat "${first}/max_brightness" 2>/dev/null)

  if [ -n "${current}" ] && [ -n "${maximum}" ] && [ "${maximum}" -gt 0 ] && [ "${current}" != "${previous}" ]; then
    for device in "${devices[@]}"; do
      [ "${device}" = "${first}" ] && continue
      max=$(cat "${device}/max_brightness" 2>/dev/null) || continue
      value=$(( current * max / maximum ))
      [ "${value}" -lt 1 ] && value=1
      echo "${value}" > "${device}/brightness" 2>/dev/null
    done
    echo "${held}" > "${first}/brightness" 2>/dev/null
  fi

  sleep 0.2
done
