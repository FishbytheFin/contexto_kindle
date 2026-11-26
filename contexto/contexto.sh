#!/bin/sh
# Name: Contexto
# Author: Finn :)
# DontUseFBInk

KTERM="/mnt/us/extensions/kterm/bin/kterm"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_SCRIPT="/mnt/us/documents/contexto/game.sh"

# Launch kterm and run the game script interactively
"$KTERM" -e "bash $GAME_SCRIPT"
