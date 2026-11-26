#!/bin/sh
# Name: contexto_helper
# Author: don't use outside of kterm
# DontUseFBInk

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PUZZLE_DIR="$SCRIPT_DIR/puzzles"

# Pick a random .json file from the puzzles directory (BusyBox-safe)
pick_random_puzzle() {
  PUZZLE_FILE=$(ls "$PUZZLE_DIR"/*.json 2>/dev/null | awk 'BEGIN{srand()} {a[NR]=$0} END{if (NR>0) print a[int(rand()*NR)+1]}')

  if [ -z "$PUZZLE_FILE" ] || [ ! -f "$PUZZLE_FILE" ]; then
    echo "Error: No .json puzzle files found in '$PUZZLE_DIR'."
    exit 1
  fi
}

# Lightweight JSON reader for flat {"word": rank} files
get_rank() {
  local word="$1"
  local file="$2"
  local match

  match=$(grep -oE "\"${word}\"[[:space:]]*:[[:space:]]*[0-9]+" "$file" | head -n 1)

  if [ -n "$match" ]; then
    echo "${match##*:}" | tr -d '[:space:]'
  fi
}

# ANSI color codes
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
BOLD="\033[1m"
RESET="\033[0m"

pick_random_puzzle
guesses=0

printf "%bGuess the secret word!%b (Type 'quit' to exit)\n" "$BOLD" "$RESET"

while true; do
  printf "\nEnter a word: "
  read -r raw_input

  # Trim whitespace and convert to lowercase
  guess=$(echo "$raw_input" | xargs | tr '[:upper:]' '[:lower:]')

  if [ "$guess" = "quit" ] || [ "$guess" = "exit" ]; then
    echo "Thanks for playing!"
    break
  fi

  # Reject empty or non-alphabetic input (POSIX-safe)
  case "$guess" in
    ''|*[!a-z]*)
      echo "Please enter a single alphabetic word."
      continue
      ;;
  esac

  rank=$(get_rank "$guess" "$PUZZLE_FILE")

  if [ -z "$rank" ]; then
    echo "Sorry, '$guess' is not in the dictionary."
    continue
  fi

  guesses=$((guesses + 1))

  if [ "$rank" -eq 1 ]; then
    printf "%b%bYou got it! The secret word is '%s' (Rank #1).%b\n" "$GREEN" "$BOLD" "$guess" "$RESET"
    echo "Solved in $guesses guesses."

    printf "\nPlay again? (y/n): "
    read -r replay
    replay=$(echo "$replay" | xargs | tr '[:upper:]' '[:lower:]')

    if [ "$replay" = "y" ] || [ "$replay" = "yes" ]; then
      guesses=0
      pick_random_puzzle
      printf "\n%bStarting a new game!%b\n" "$BOLD" "$RESET"
      continue
    else
      echo "Thanks for playing!"
      break
    fi
  elif [ "$rank" -le 300 ]; then
    printf "%b'%s' -> Rank #%s (Very close!)%b\n" "$GREEN" "$guess" "$rank" "$RESET"
  elif [ "$rank" -le 1500 ]; then
    printf "%b'%s' -> Rank #%s (Getting warmer)%b\n" "$YELLOW" "$guess" "$rank" "$RESET"
  else
    printf "%b'%s' -> Rank #%s (Cold)%b\n" "$RED" "$guess" "$rank" "$RESET"
  fi
done
