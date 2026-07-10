import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/game_models.dart';
import '../services/game_provider.dart';

class WordGrid extends StatelessWidget {
  final GameState game;
  const WordGrid({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        final cellSize = availableSize / game.gridSize;

        return Center(
          child: SizedBox(
            width: availableSize,
            height: availableSize,
            child: _GridInteraction(
              game: game,
              cellSize: cellSize,
              totalSize: availableSize,
            ),
          ),
        );
      },
    );
  }
}

class _GridInteraction extends StatelessWidget {
  final GameState game;
  final double cellSize;
  final double totalSize;

  const _GridInteraction({
    required this.game,
    required this.cellSize,
    required this.totalSize,
  });

  CellPosition? _positionToCell(Offset localPos) {
    final row = (localPos.dy / cellSize).floor();
    final col = (localPos.dx / cellSize).floor();
    if (row < 0 || row >= game.gridSize || col < 0 || col >= game.gridSize) return null;
    return CellPosition(row, col);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return GestureDetector(
      onPanStart: (d) {
        final cell = _positionToCell(d.localPosition);
        if (cell != null) provider.startSelection(cell);
      },
      onPanUpdate: (d) {
        final cell = _positionToCell(d.localPosition);
        if (cell != null) provider.updateSelection(cell);
      },
      onPanEnd: (_) => provider.endSelection(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF13132A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: game.gridSize,
              childAspectRatio: 1,
            ),
            itemCount: game.gridSize * game.gridSize,
            itemBuilder: (_, index) {
              final row = index ~/ game.gridSize;
              final col = index % game.gridSize;
              final pos = CellPosition(row, col);
              final letter = game.grid[row][col];
              final highlightColor = provider.highlightColorFor(pos);
              final isSelected = provider.isSelected(pos);

              return _GridCell(
                letter: letter,
                highlightColor: highlightColor,
                isSelected: isSelected,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  final String letter;
  final Color? highlightColor;
  final bool isSelected;

  const _GridCell({
    required this.letter,
    this.highlightColor,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    Color textColor = Colors.white38;

    if (highlightColor != null) {
      bg = highlightColor!.withOpacity(0.25);
      textColor = highlightColor!;
    } else if (isSelected) {
      bg = const Color(0xFF6C63FF).withOpacity(0.3);
      textColor = Colors.white;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: isSelected && highlightColor == null
            ? Border.all(color: const Color(0xFF6C63FF).withOpacity(0.6), width: 1)
            : null,
      ),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.spaceGrotesk(
            color: textColor,
            fontSize: 13,
            fontWeight: highlightColor != null || isSelected
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
