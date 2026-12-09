import json
from typing import Any
def read_json(path:str) -> dict:
    """
    Reads a JSON file and returns a dictionary.
    """
    with open(path, 'r', encoding='utf-8') as f:
        return json.load(f)

def write_json(path:str, data:dict) -> None:
    """
    Writes a dictionary to a file and indent by 2 spaces.
    """
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2)

def count_lines(path:str) -> int:
    """
    Counts and returns the number of non empty lines in a text file
    """
    line_counter = 0
    with open(path, 'r') as f:
        for line in f:
            if line.strip():
                line_counter +=1
    return line_counter

write_json("t.json", {"a": [1, 2]})
print(read_json("t.json") == {"a": [1, 2]}) 
with open("t.txt", "w") as f:
    f.write("a\n\nb\n")
print(count_lines("t.txt"))   