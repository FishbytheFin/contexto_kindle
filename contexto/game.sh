#!/bin/sh
# Name: contexto_helper
# Author: don't use outside of kterm
# DontUseFBInk

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PUZZLE_FILE="$SCRIPT_DIR/puzzles/puzzle_king.json"

if [[ ! -f "$PUZZLE_FILE" ]]; then
  echo "Error: '$PUZZLE_FILE' not found."
  echo "Run the Python script with SECRET_WORD = \"king\" first."
  exit 1
fi

# Lightweight JSON reader for flat {"word": rank} files
get_rank() {
  local word="$1"
  local file="$2"
  local match

  # Match the exact quoted key and its numeric value
  match=$(grep -oE "\"${word}\"[[:space:]]*:[[:space:]]*[0-9]+" "$file" | head -n 1)

  if [[ -n "$match" ]]; then
    # Strip everything through the colon and remove any whitespace
    echo "${match##*:}" | tr -d '[:space:]'
  fi
}

# ANSI color codes
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
BOLD="\033[1m"
RESET="\033[0m"

guesses=0

echo -e "${BOLD}Guess the secret word!${RESET} (Type 'quit' to exit)"

while true; do
  read -rp $'\nEnter a word: ' raw_input

  # Trim whitespace and convert to lowercase
  guess=$(echo "$raw_input" | xargs | tr '[:upper:]' '[:lower:]')

  if [[ "$guess" == "quit" || "$guess" == "exit" ]]; then
    echo "Thanks for playing!"
    break
  fi

  # Reject empty or non-alphabetic input (also keeps regex matching safe)
  if [[ ! "$guess" =~ ^[a-z]+$ ]]; then
    echo "Please enter a single alphabetic word."
    continue
  fi

  rank=$(get_rank "$guess" "$PUZZLE_FILE")

  if [[ -z "$rank" ]]; then
    echo "Sorry, '$guess' is not in the dictionary."
    continue
  fi

  ((guesses++))

  if [[ "$rank" -eq 1 ]]; then
    echo -e "${GREEN}${BOLD}You got it! The secret word is '$guess' (Rank #1).${RESET}"
    echo "Solved in $guesses guesses."
    break
  elif [[ "$rank" -le 300 ]]; then
    echo -e "${GREEN}'$guess' → Rank #$rank (Very close!)${RESET}"
  elif [[ "$rank" -le 1500 ]]; then
    echo -e "${YELLOW}'$guess' → Rank #$rank (Getting warmer)${RESET}"
  else
    echo -e "${RED}'$guess' → Rank #$rank (Cold)${RESET}"
  fi
done
