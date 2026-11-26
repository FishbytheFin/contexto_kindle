from wordfreq import top_n_list

words = [w for w in top_n_list("en", 50000) if w.isalpha()]

with open("common_words.txt", "w", encoding="utf-8") as f:
    f.write("\n".join(words))
