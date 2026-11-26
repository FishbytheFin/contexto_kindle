# Contexto for Kindle

An offline, terminal-based clone of [Contexto](https://contexto.me/) designed to run on a jailbroken Kindle using **kterm**.

Words are ranked by semantic similarity using pre-trained **GloVe** word embeddings and cosine similarity. Guess words until you find the secret word (Rank `#1`).

## Features

* **100% Offline:** All puzzle rankings are pre-computed into lightweight JSON files.
* **Zero Extra Dependencies on Kindle:** Written in POSIX/BusyBox-compatible shell script—no `jq` or Python required on the device.
* **Random Puzzles:** Automatically selects a random puzzle from the `puzzles/` folder each round.

## Requirements

* A jailbroken Kindle with **KUAL** and **kterm** installed (`/mnt/us/extensions/kterm/`).
* *(Optional)* Python 3 and `numpy` on a PC if you want to generate new puzzles.

## Installation

1. Clone or download this repository:
   ```bash
   git clone https://github.com/FishbytheFin/contexto_kindle.git
   ```
2. Copy the launcher scriptlet to `/mnt/us/documents/` on your Kindle.
3. Copy `contexto_helper.sh` and the `puzzles/` folder to your Kindle (in the directory referenced by the launcher script).
4. Make the scripts executable:
   ```bash
   chmod +x contexto_helper.sh
   ```

## How to Play

1. Open the **Contexto** scriptlet from your Kindle library to launch `kterm`.
2. Type a single word and press Enter to see its similarity rank.
   * **Green (`#2–#300`):** Very close
   * **Yellow (`#301–#1500`):** Getting warmer
   * **Red (`#1501+`):** Cold
3. Find Rank `#1` to win, or type `quit` at any time to exit.

## Generating More Puzzles

1. Download Stanford's pre-trained GloVe embeddings (e.g., `glove.6B.300d.txt`).
2. Run the included Python generator script with your chosen secret word(s) to output `puzzle_<word>.json` files.
3. Drop the generated `.json` files into the `puzzles/` folder on your Kindle.

## Credits

* Inspired by [Contexto](https://contexto.me/).
* Word similarity powered by [Stanford GloVe](https://nlp.stanford.edu/projects/glove/).
