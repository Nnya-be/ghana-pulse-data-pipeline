from typing import Any

def count_letters(word : str) -> dict:
    """
    Count the occurrences of each letter in a given word.
    """
    letter_count = {}
    for letter in word:
        letter_count[letter] = letter_count.get(letter,0) + 1
    return letter_count


def invert(d: dict) -> dict:
    """
    Invert a dictionary by swapping keys and values.
    """
    inverted_dict = {}
    for key, value in d.items():
        if value in inverted_dict:
            inverted_dict[value].append(key)
        else:
            inverted_dict[value] = [key]
    return inverted_dict

def get_or_default(d: dict, key:Any, default:Any) -> Any:
    """
    Get the value for a given key from a dictionary, or return a default value if the key is not found.
    """
    if key in d:
        return d[key]
    else:
        return default