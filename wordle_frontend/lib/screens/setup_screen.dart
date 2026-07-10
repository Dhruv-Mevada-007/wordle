import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_provider.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _themeController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _themeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _startGame(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final provider = context.read<GameProvider>();
    provider.theme = _themeController.text;
    await provider.generateGame();

    if (!context.mounted) return;
    if (provider.errorMessage == null && provider.gameState != null) {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const GameScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _Header(),
              const SizedBox(height: 44),

              // Theme input
              _Label('Your Theme'),
              const SizedBox(height: 10),
              _GlowTextField(
                controller: _themeController,
                focusNode: _focusNode,
                hint: 'e.g. Ocean, Harry Potter, Space...',
              ),
              const SizedBox(height: 32),

              // Word count slider
              _Label('Number of Words  ·  ${provider.wordCount}'),
              const SizedBox(height: 12),
              _WordCountSlider(),
              const SizedBox(height: 32),

              // Difficulty
              _Label('Difficulty'),
              const SizedBox(height: 12),
              _DifficultyPicker(),
              const SizedBox(height: 44),

              // Error
              if (provider.errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4D6D).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF4D6D).withOpacity(0.4)),
                  ),
                  child: Text(
                    provider.errorMessage!,
                    style: GoogleFonts.inter(color: const Color(0xFFFF6B8A), fontSize: 13),
                  ),
                ),

              // Start button
              _StartButton(
                isLoading: provider.isLoading,
                onTap: () => _startGame(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
              ),
              child: const Icon(Icons.grid_view_rounded,
                  color: Color(0xFF6C63FF), size: 28),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WordQuest',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    )),
                Text('AI Word Finder',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF6C63FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    )),
              ],
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Tell the AI what world\nyou want to explore.',
          style: GoogleFonts.spaceGrotesk(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'It\'ll generate the words and hide them in the grid — you find them.',
          style: GoogleFonts.inter(
            color: Colors.white38,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        color: Colors.white60,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _GlowTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;

  const _GlowTextField({
    required this.controller,
    required this.focusNode,
    required this.hint,
  });

  @override
  State<_GlowTextField> createState() => _GlowTextFieldState();
}

class _GlowTextFieldState extends State<_GlowTextField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(() => setState(() => _focused = widget.focusNode.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: _focused
            ? [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.25), blurRadius: 16, spreadRadius: 2)]
            : [],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: GoogleFonts.inter(color: Colors.white24),
          filled: true,
          fillColor: const Color(0xFF1A1A2E),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
          ),
          prefixIcon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF6C63FF), size: 20),
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0);
  }
}

class _WordCountSlider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF6C63FF),
            inactiveTrackColor: const Color(0xFF6C63FF).withOpacity(0.15),
            thumbColor: const Color(0xFF6C63FF),
            overlayColor: const Color(0xFF6C63FF).withOpacity(0.15),
            trackHeight: 3,
          ),
          child: Slider(
            value: provider.wordCount.toDouble(),
            min: 3,
            max: 20,
            divisions: 17,
            onChanged: (v) {
              provider.wordCount = v.round();
              // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
              provider.notifyListeners();
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('3', style: GoogleFonts.inter(color: Colors.white24, fontSize: 11)),
              Text('20', style: GoogleFonts.inter(color: Colors.white24, fontSize: 11)),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }
}

class _DifficultyPicker extends StatelessWidget {
  static const _options = ['easy', 'medium', 'hard'];
  static const _labels = ['Easy', 'Medium', 'Hard'];
  static const _colors = [Color(0xFF43D9AD), Color(0xFFFFBE0B), Color(0xFFFF6584)];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Row(
      children: List.generate(3, (i) {
        final selected = provider.difficulty == _options[i];
        return Expanded(
          child: GestureDetector(
            onTap: () {
              provider.difficulty = _options[i];
              // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
              provider.notifyListeners();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: selected ? _colors[i].withOpacity(0.15) : const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? _colors[i] : Colors.white12,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  _labels[i],
                  style: GoogleFonts.inter(
                    color: selected ? _colors[i] : Colors.white38,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    ).animate().fadeIn(delay: 300.ms);
  }
}

class _StartButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _StartButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('Generating words...',
                          style: GoogleFonts.inter(
                              color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                      const SizedBox(width: 10),
                      Text('Generate & Play',
                          style: GoogleFonts.spaceGrotesk(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15, end: 0);
  }
}
