import json
from pathlib import Path
import numpy as np


def load_word_list(filepath: str) -> set[str]:
    """Load a plain-text dictionary (one word per line) into a lowercase set."""
    with open(filepath, "r", encoding="utf-8") as f:
        return {line.strip().lower() for line in f if line.strip().isalpha()}


def load_glove_embeddings(
    glove_path: str, allowed_words: set[str] | None = None
) -> tuple[list[str], np.ndarray]:
    """
    Stream a GloVe text file and keep only words in `allowed_words`.
    Returns a list of words and an L2-normalized NumPy matrix (N x D).
    """
    words = []
    vectors = []

    with open(glove_path, "r", encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip().split(" ")
            word = parts[0]

            # Filter out non-alphabetic tokens and words outside your dictionary
            if not word.isalpha():
                continue
            if allowed_words is not None and word not in allowed_words:
                continue

            vec = np.asarray(parts[1:], dtype=np.float32)
            words.append(word)
            vectors.append(vec)

    matrix = np.vstack(vectors)

    # L2-normalize every row so cosine similarity becomes a fast dot product
    norms = np.linalg.norm(matrix, axis=1, keepdims=True)
    norms = np.where(norms == 0, 1.0, norms)
    matrix /= norms

    return words, matrix


def generate_rank_file(
    secret_word: str,
    words: list[str],
    matrix: np.ndarray,
    output_path: str,
) -> None:
    """Compute cosine similarity against `secret_word` and save ranks to JSON."""
    secret_word = secret_word.lower()
    if secret_word not in words:
        raise ValueError(f"Secret word '{secret_word}' not found in filtered vocabulary.")

    target_idx = words.index(secret_word)
    target_vec = matrix[target_idx]

    # Dot product of normalized vectors = cosine similarity
    similarities = matrix @ target_vec

    # Sort indices from highest similarity to lowest
    sorted_indices = np.argsort(-similarities)

    # Map each word to its 1-based rank (secret word = 1)
    ranks = {words[idx]: rank for rank, idx in enumerate(sorted_indices, start=1)}

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(ranks, f)

    # Print the top 10 closest words as a quick sanity check
    top_10 = [(words[i], round(float(similarities[i]), 4)) for i in sorted_indices[:10]]
    print(f"Saved {len(ranks):,} ranked words to {output_path}")
    print("Top 10:", top_10)


if __name__ == "__main__":
    GLOVE_FILE = "glove.6B.300d.txt"      # Download from Stanford NLP
    WORDLIST_FILE = "common_words.txt"    # Optional: e.g., top 30k-50k English words
    # SECRET_WORD = input("Secret Word: ")
    # OUTPUT_FILE = f"puzzle_{SECRET_WORD}.json"
    PUZZLES = [
    "dog", "cat", "horse", "elephant", "tiger", "shark", "eagle", "penguin", "dolphin", "spider",
    "butterfly", "bear", "wolf", "rabbit", "turtle", "snake", "monkey", "whale", "owl", "frog",
    "duck", "apple", "bread", "cheese", "coffee", "pizza", "chocolate", "banana", "sugar", "butter",
    "soup", "pasta", "honey", "lemon", "onion", "garlic", "potato", "tomato", "chicken", "wine",
    "cake", "chair", "table", "lamp", "mirror", "clock", "pillow", "blanket", "candle", "umbrella",
    "scissors", "hammer", "ladder", "key", "wallet", "backpack", "bottle", "spoon", "knife", "plate",
    "soap", "towel", "broom", "bucket", "rope", "magnet", "ocean", "mountain", "river", "forest",
    "desert", "island", "volcano", "glacier", "rainbow", "thunder", "lightning", "snow", "rain", "wind",
    "cloud", "sun", "moon", "star", "planet", "flower", "hospital", "library", "museum", "airport",
    "castle", "bridge", "prison", "stadium", "theater", "church", "bakery", "farm", "garden", "beach",
    "cave", "train", "airplane", "bicycle", "submarine", "rocket", "tractor", "compass", "camera", "guitar",
    "piano", "violin", "drum", "telescope", "battery", "engine", "jacket", "shoe", "hat", "glove",
    "scarf", "ring", "crown", "glasses", "belt", "pocket", "doctor", "teacher", "pirate", "astronaut",
    "chef", "detective", "artist", "soldier", "king", "queen", "wizard", "art", "music", "dream",
    "shadow", "fire", "ice", "gold", "diamond", "silver", "paper", "glass", "wood", "iron",
    "time", "magic", "poison"]

    allowed = load_word_list(WORDLIST_FILE) if Path(WORDLIST_FILE).exists() else None
    vocab, normalized_matrix = load_glove_embeddings(GLOVE_FILE, allowed)

    for word in PUZZLES:
        OUTPUT_FILE = f"contexto/puzzles/puzzle_{word}.json"
        print(f"Generating rank file: {OUTPUT_FILE}")
        generate_rank_file(word, vocab, normalized_matrix, OUTPUT_FILE)
