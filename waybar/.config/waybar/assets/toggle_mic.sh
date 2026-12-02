#!/bin/sh

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle || exit 1
status=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@) || exit 1

case "$status" in
*'[MUTED]'*) sound=microphone-muted-teamspeak.mp3 ;;
*) sound=microphone-activated-teamspeak.mp3 ;;
esac

exec ffplay -volume 15 -nodisp -autoexit -loglevel error "$HOME/Audios/songScriptMicrophone/$sound"
