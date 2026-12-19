#!/bin/zsh
# Spotify helpers for StableBar's Spotify widget, mirroring
# sketchybar/items/spotify.lua and spotify_popup.lua.
#   volume            print {"values":{"volume":N}} (0-100) as JSON
#   set N             set Spotify's own volume to N (0-100)
#   toggle-mute       0 <-> the last non-zero volume
#   control VERB      next | previous | playpause
#   open-track        open the current track in Spotify
# Never `tell` a closed Spotify: that would launch it.

last_file="${TMPDIR:-/tmp/}stablebar_spotify_volume"

running() { pgrep -xq Spotify }

spotify() { osascript -e "tell application \"Spotify\" to $1" 2>/dev/null }

case "$1" in
  volume)
    v=0
    running && v=$(spotify 'sound volume')
    [[ "$v" == <-> ]] || v=0
    icon=speaker.wave.2.fill
    (( v == 0 )) && icon=speaker.slash.fill
    printf '{"text":"","values":{"volume":%d},"fields":{"volume":"%d","speaker":"%s"}}\n' \
      "$v" "$v" "$icon"
    ;;
  set)
    running || exit 0
    n=${2%.*}
    [[ "$n" == <-> ]] || exit 1
    (( n > 0 )) && print -r -- "$n" >| "$last_file"
    spotify "set sound volume to $n" >/dev/null
    ;;
  toggle-mute)
    running || exit 0
    v=$(spotify 'sound volume')
    if (( v > 0 )); then
      print -r -- "$v" >| "$last_file"
      spotify 'set sound volume to 0' >/dev/null
    else
      back=$(cat "$last_file" 2>/dev/null)
      [[ "$back" == <-> ]] || back=50
      spotify "set sound volume to $back" >/dev/null
    fi
    ;;
  control)
    case "$2" in
      next) mc=next-track verb='next track' ;;
      previous) mc=previous-track verb='previous track' ;;
      playpause) mc=toggle-play-pause verb=playpause ;;
      *) exit 1 ;;
    esac
    if ! running; then
      open -a Spotify
    elif media-control get 2>/dev/null | grep -q '"com.spotify.client"'; then
      media-control "$mc"
    else
      spotify "$verb" >/dev/null
    fi
    ;;
  open-track)
    running || exit 0
    url=$(spotify 'spotify url of current track')
    [[ -n "$url" ]] && open "$url"
    ;;
  *)
    exit 1
    ;;
esac
