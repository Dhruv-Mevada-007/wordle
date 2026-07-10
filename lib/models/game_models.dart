import 'package:flutter/material.dart';

class WordGridResponse {
  final List<String> words;
  final List<List<String>> grid;
  final int gridSize;

  WordGridResponse({
    required this.words,
    required this.grid,
    required this.gridSize,
  });

  factory WordGridResponse.fromJson(Map<String, dynamic> json) {
    return WordGridResponse(
      words: List<String>.from(json['words']),
      grid: (json['grid'] as List)
          .map((row) => List<String>.from(row))
          .toList(),
      gridSize: json['grid_size'],
    );
  }
}

class CellPosition {
  final int row;
  final int col;

  const CellPosition(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is CellPosition && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

class FoundWord {
  final String word;
  final List<CellPosition> cells;
  final Color color;

  FoundWord({required this.word, required this.cells, required this.color});
}

class GameState {
  final List<String> words;
  final List<List<String>> grid;
  final int gridSize;
  final List<FoundWord> foundWords;
  final Set<String> foundWordSet;

  GameState({
    required this.words,
    required this.grid,
    required this.gridSize,
    required this.foundWords,
    required this.foundWordSet,
  });

  bool get isComplete => foundWordSet.length == words.length;
}
