from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import httpx
import json
import random
import string

app = FastAPI(title="Word Finder Game API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

MISTRAL_API_KEY = "6ZrhwZxOAg6gm282J2ggw91dSo9FyrHN"
MISTRAL_API_URL = "https://api.mistral.ai/v1/chat/completions"


# ---------- Models ----------

class GenerateRequest(BaseModel):
    theme: str
    word_count: int
    difficulty: Optional[str] = "medium"  # easy / medium / hard


class WordGridResponse(BaseModel):
    words: List[str]
    grid: List[List[str]]
    grid_size: int


# ---------- Helpers ----------

def get_grid_size(word_count: int, difficulty: str) -> int:
    base = {
        "easy": 10,
        "medium": 13,
        "hard": 16,
    }.get(difficulty, 13)
    # Scale up a little if there are many words
    if word_count > 10:
        base += 2
    return base


def place_words_in_grid(words: List[str], size: int) -> List[List[str]]:
    """Place words in the grid in all 8 directions, then fill blanks."""
    grid = [[''] * size for _ in range(size)]
    DIRECTIONS = [
        (0, 1),   # right
        (0, -1),  # left
        (1, 0),   # down
        (-1, 0),  # up
        (1, 1),   # down-right
        (1, -1),  # down-left
        (-1, 1),  # up-right
        (-1, -1), # up-left
    ]

    def can_place(word, row, col, dr, dc):
        for i, ch in enumerate(word):
            r, c = row + dr * i, col + dc * i
            if r < 0 or r >= size or c < 0 or c >= size:
                return False
            if grid[r][c] not in ('', ch):
                return False
        return True

    def place(word, row, col, dr, dc):
        for i, ch in enumerate(word):
            grid[row + dr * i][col + dc * i] = ch

    placed = []
    for word in words:
        word = word.upper()
        tries = 0
        shuffled_dirs = DIRECTIONS[:]
        random.shuffle(shuffled_dirs)
        placed_ok = False
        while tries < 200 and not placed_ok:
            dr, dc = shuffled_dirs[tries % len(shuffled_dirs)]
            row = random.randint(0, size - 1)
            col = random.randint(0, size - 1)
            if can_place(word, row, col, dr, dc):
                place(word, row, col, dr, dc)
                placed.append(word)
                placed_ok = True
            tries += 1

    # Fill remaining cells
    for r in range(size):
        for c in range(size):
            if grid[r][c] == '':
                grid[r][c] = random.choice(string.ascii_uppercase)

    return grid, placed


# ---------- Routes ----------

@app.post("/generate", response_model=WordGridResponse)
async def generate_word_grid(req: GenerateRequest):
    if req.word_count < 1 or req.word_count > 20:
        raise HTTPException(status_code=400, detail="word_count must be between 1 and 20")

    # Ask Mistral to generate theme-appropriate words
    prompt = (
        f"Generate exactly {req.word_count} unique English words related to the theme: '{req.theme}'. "
        f"Difficulty level: {req.difficulty}. "
        f"Rules:\n"
        f"- Each word must be between 3 and 12 characters\n"
        f"- No spaces or hyphens\n"
        f"- Return ONLY a JSON array of strings, nothing else. Example: [\"WORD1\",\"WORD2\"]"
    )

    headers = {
        "Authorization": f"Bearer {MISTRAL_API_KEY}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": "mistral-small-latest",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.7,
        "max_tokens": 300,
    }

    async with httpx.AsyncClient(timeout=30) as client:
        resp = await client.post(MISTRAL_API_URL, headers=headers, json=payload)

    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail=f"Mistral API error: {resp.text}")

    raw = resp.json()["choices"][0]["message"]["content"].strip()

    # Parse JSON array from response
    try:
        # Strip any markdown fences if present
        raw = raw.replace("```json", "").replace("```", "").strip()
        words = json.loads(raw)
        words = [w.upper().strip() for w in words if isinstance(w, str) and w.isalpha()]
        words = list(dict.fromkeys(words))[:req.word_count]  # deduplicate, limit
    except Exception:
        raise HTTPException(status_code=500, detail="Failed to parse words from AI response")

    if not words:
        raise HTTPException(status_code=500, detail="AI returned no valid words")

    size = get_grid_size(len(words), req.difficulty)
    grid, placed_words = place_words_in_grid(words, size)

    return WordGridResponse(words=placed_words, grid=grid, grid_size=size)


@app.get("/health")
async def health():
    return {"status": "ok"}
