#!/bin/zsh
# Pomodoro for StableBar, after sketchybar/items/pomodoro.lua.
#   status           widget output; 1 s polling while running
#   start SECONDS    start (replaces a running timer)
#   custom TEXT      start from "MM:SS" or plain minutes
#   stop             stop
#   toggle           right click: stop if running, else 25 minutes
# State: one line in $TMPDIR, the end time (epoch) or "done".

state="${TMPDIR:-/tmp/}stablebar_pomodoro"
sounds=/System/Library/PrivateFrameworks/ScreenReader.framework/Versions/A/Resources/Sounds
sound() { afplay "$sounds/$1" >/dev/null 2>&1 &! }

start() {
  [[ "$1" == <1-> ]] || exit 1
  print -r -- $(( EPOCHSECONDS + $1 )) >| "$state"
  sound TrackingOn.aiff
}

zmodload zsh/datetime
setopt extendedglob
read_state() { [[ -r "$state" ]] && print -r -- "$(<"$state")" }
case "$1" in
  start) start "$2" ;;
  custom)
    v="${2// /}"
    if [[ "$v" == (#b)(<->):(<->) ]]; then
      start $(( match[1] * 60 + match[2] ))
    elif [[ "$v" == <-> ]]; then
      start $(( v * 60 ))
    else
      exit 1
    fi
    ;;
  stop)
    rm -f "$state"
    sound TrackingOff.aiff
    ;;
  toggle)
    end=$(read_state)
    if [[ "$end" == <-> ]] && (( end > EPOCHSECONDS )); then
      "$0" stop
    else
      start $(( 25 * 60 ))
    fi
    ;;
  status)
    end=$(read_state)
    if [[ "$end" == <-> ]]; then
      left=$(( end - EPOCHSECONDS ))
      if (( left > 0 )); then
        printf '{"text":"%02d:%02d","state":"active","interval":1,"fields":{"remaining":"%02d:%02d","running":"1"}}\n' \
          $(( left / 60 )) $(( left % 60 )) $(( left / 60 )) $(( left % 60 ))
        exit 0
      fi
      print -r -- done >| "$state"
      sound GuideSuccess.aiff
      osascript -e 'tell application "System Events" to display dialog "Timer finished!" buttons {"OK"} default button "OK" with title "Pomodoro" with icon caution' >/dev/null 2>&1 &!
    fi
    if [[ "$(read_state)" == done ]]; then
      print '{"text":"Done!","state":"warning","interval":60,"fields":{"remaining":"Done!","running":""}}'
    else
      print '{"text":"","interval":60,"fields":{"remaining":"","running":""}}'
    fi
    ;;
  *) exit 1 ;;
esac
