import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/api_service.dart';

// Highlight colors for found words
const _wordColors = [
  Color(0xFF6C63FF),
  Color(0xFFFF6584),
  Color(0xFF43D9AD),
  Color(0xFFFFBE0B),
  Color(0xFFFF6B35),
  Color(0xFF00B4D8),
  Color(0xFFA8DADC),
  Color(0xFFE63946),
  Color(0xFF57CC99),
  Color(0xFFF4A261),
  Color(0xFF8338EC),
  Color(0xFF3A86FF),
];

class GameProvider extends ChangeNotifier {
  // Setup page state
  String theme = '';
  int wordCount = 8;
  String difficulty = 'medium';

  // Game state
  bool isLoading = false;
  String? errorMessage;
  GameState? gameState;

  // Selection state
  List<CellPosition> currentSelection = [];
  CellPosition? selectionStart;
  CellPosition? selectionEnd;

  int _colorIndex = 0;

  Color get nextColor => _wordColors[_colorIndex % _wordColors.length];

  Future<void> generateGame() async {
    if (theme.trim().isEmpty) {
      errorMessage = 'Please enter a theme.';
      notifyListeners();
      return;
    }
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.generateWordGrid(
        theme: theme.trim(),
        wordCount: wordCount,
        difficulty: difficulty,
      );

      gameState = GameState(
        words: response.words,
        grid: response.grid,
        gridSize: response.gridSize,
        foundWords: [],
        foundWordSet: {},
      );
      _colorIndex = 0;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void resetGame() {
    gameState = null;
    currentSelection = [];
    selectionStart = null;
    selectionEnd = null;
    errorMessage = null;
    notifyListeners();
  }

  // ---------- Selection Logic ----------

  void startSelection(CellPosition pos) {
    selectionStart = pos;
    selectionEnd = pos;
    currentSelection = [pos];
    notifyListeners();
  }

  void updateSelection(CellPosition pos) {
    if (selectionStart == null) return;
    selectionEnd = pos;
    currentSelection = _computeLine(selectionStart!, pos);
    notifyListeners();
  }

  void endSelection() {
    if (currentSelection.isEmpty || gameState == null) {
      _clearSelection();
      return;
    }

    final selectedWord = currentSelection
        .map((p) => gameState!.grid[p.row][p.col])
        .join();
    final reversed = selectedWord.split('').reversed.join();

    String? matched;
    for (final word in gameState!.words) {
      if (!gameState!.foundWordSet.contains(word)) {
        if (word == selectedWord || word == reversed) {
          matched = word;
          break;
        }
      }
    }

    if (matched != null) {
      final color = nextColor;
      _colorIndex++;

      final updated = FoundWord(
        word: matched,
        cells: List.from(currentSelection),
        color: color,
      );

      final newFoundWords = [...gameState!.foundWords, updated];
      final newFoundSet = {...gameState!.foundWordSet, matched};

      gameState = GameState(
        words: gameState!.words,
        grid: gameState!.grid,
        gridSize: gameState!.gridSize,
        foundWords: newFoundWords,
        foundWordSet: newFoundSet,
      );
    }

    _clearSelection();
    notifyListeners();
  }

  void _clearSelection() {
    currentSelection = [];
    selectionStart = null;
    selectionEnd = null;
  }

  List<CellPosition> _computeLine(CellPosition start, CellPosition end) {
    final dr = (end.row - start.row);
    final dc = (end.col - start.col);

    // Must be horizontal, vertical, or diagonal
    if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) {
      return [start];
    }

    final steps = dr.abs() > dc.abs() ? dr.abs() : dc.abs();
    if (steps == 0) return [start];

    final stepR = dr == 0 ? 0 : dr ~/ dr.abs();
    final stepC = dc == 0 ? 0 : dc ~/ dc.abs();

    return List.generate(
      steps + 1,
      (i) => CellPosition(start.row + stepR * i, start.col + stepC * i),
    );
  }

  // ---------- Helpers ----------

  Color? highlightColorFor(CellPosition pos) {
    if (gameState == null) return null;
    for (final fw in gameState!.foundWords) {
      if (fw.cells.contains(pos)) return fw.color;
    }
    return null;
  }

  bool isSelected(CellPosition pos) => currentSelection.contains(pos);
}
