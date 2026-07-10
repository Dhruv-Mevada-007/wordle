# WordQuest — AI Word Finder Game

An AI-powered word search game: pick a theme, tell the AI how many words, and find them hidden in the grid.

---

## Project Structure

```
word_finder/
├── backend/          ← FastAPI + Mistral AI
│   ├── main.py
│   └── requirements.txt
└── flutter_app/      ← Flutter frontend
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   ├── screens/
    │   ├── services/
    │   └── widgets/
    └── pubspec.yaml
```

---

## Backend Setup

### 1. Install dependencies
```bash
cd backend
pip install -r requirements.txt
```

### 2. Add your Mistral API key
Open `main.py` and replace:
```python
MISTRAL_API_KEY = "YOUR_MISTRAL_API_KEY_HERE"
```

### 3. Run the server
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The API will be live at `http://localhost:8000`.  
Check `http://localhost:8000/docs` for the interactive Swagger UI.

---

## Flutter Setup

### 1. Install dependencies
```bash
cd flutter_app
flutter pub get
```

### 2. Set the backend URL
Open `lib/services/api_service.dart` and update `baseUrl`:

| Platform           | URL                        |
|--------------------|----------------------------|
| Android emulator   | `http://10.0.2.2:8000`     |
| iOS simulator      | `http://localhost:8000`    |
| Physical device    | `http://<your-local-ip>:8000` |

### 3. Run the app
```bash
flutter run
```

---

## How It Works

1. **Setup screen** — enter a theme (e.g. "Harry Potter"), choose word count (3–20) and difficulty.
2. **AI generation** — Mistral generates theme-appropriate words, the backend places them into a randomized grid (8 directions).
3. **Game screen** — swipe across the grid to select words; correctly found words are highlighted in unique colors and crossed off the list.
4. **Victory screen** — once all words are found, a celebratory screen shows the full solution.

---

## API Endpoints

| Method | Path        | Description                     |
|--------|-------------|---------------------------------|
| POST   | `/generate` | Generate words + grid from theme |
| GET    | `/health`   | Health check                    |

### POST /generate — Request body
```json
{
  "theme": "Space Exploration",
  "word_count": 10,
  "difficulty": "medium"
}
```

### Response
```json
{
  "words": ["ROCKET", "ORBIT", ...],
  "grid": [["R","O","C","K",...], ...],
  "grid_size": 13
}
```

---

## Difficulty Levels

| Level  | Grid Size | Word complexity |
|--------|-----------|-----------------|
| Easy   | 10×10     | Common words    |
| Medium | 13×13     | Moderate        |
| Hard   | 16×16     | Rare/longer     |
