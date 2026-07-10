import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';

class WordListPanel extends StatelessWidget {
  final GameState game;
  const WordListPanel({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: game.words.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final word = game.words[i];
          final isFound = game.foundWordSet.contains(word);

          // Get the color for this found word
          Color? wordColor;
          if (isFound) {
            for (final fw in game.foundWords) {
              if (fw.word == word) {
                wordColor = fw.color;
                break;
              }
            }
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: isFound
                  ? (wordColor?.withOpacity(0.15) ?? const Color(0xFF1A1A2E))
                  : const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isFound
                    ? (wordColor?.withOpacity(0.5) ?? Colors.white12)
                    : Colors.white12,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isFound) ...[
                  Icon(Icons.check_circle_rounded,
                      color: wordColor ?? Colors.green, size: 13),
                  const SizedBox(width: 5),
                ],
                Text(
                  word,
                  style: GoogleFonts.spaceGrotesk(
                    color: isFound ? (wordColor ?? Colors.green) : Colors.white38,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: isFound ? TextDecoration.lineThrough : null,
                    decorationColor: wordColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
