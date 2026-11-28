import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/local/models/flashcard.dart';
import '../../../data/local/repositories/flashcard_repository.dart';
import '../../../shared/widgets/app_card.dart';

/// Spaced-repetition flashcard review (mistakes + library-generated cards).
class FlashcardReviewScreen extends ConsumerStatefulWidget {
  const FlashcardReviewScreen({super.key, this.goalMode});

  /// Falls back to the current learner profile's goal mode when omitted.
  final String? goalMode;

  @override
  ConsumerState<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends ConsumerState<FlashcardReviewScreen> {
  List<Flashcard> _cards = const [];
  int _index = 0;
  bool _showAnswer = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var goalMode = widget.goalMode ?? '';
    if (goalMode.isEmpty) {
      final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
      goalMode = profile.goalMode;
    }
    final cards = await ref.read(flashcardRepositoryProvider).getDueCards(goalMode);
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _index = 0;
      _showAnswer = false;
      _loading = false;
    });
  }

  Future<void> _rate(int quality) async {
    if (_index >= _cards.length) return;
    final card = _cards[_index];
    await ref.read(flashcardRepositoryProvider).recordReview(card.uuid, quality);
    if (!mounted) return;
    setState(() {
      _index++;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.flashcardsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final done = _cards.isEmpty || _index >= _cards.length;
    if (done) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.flashcardsTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.style_rounded,
                  size: 48,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.flashcardsEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = _cards[_index];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcardsTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_index + 1} / ${_cards.length}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showAnswer ? null : () => setState(() => _showAnswer = true),
                child: AppCard(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          card.front,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center,
                        ),
                        if (_showAnswer) ...[
                          const SizedBox(height: 20),
                          Divider(color: theme.colorScheme.outlineVariant),
                          const SizedBox(height: 20),
                          Text(
                            card.back,
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            SpacedRepetition.scheduleCaption(
                              easeFactor: card.easeFactor,
                              intervalDays: card.intervalDays,
                              repetitions: card.repetitions,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if ((card.explanation ?? '').trim().isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              l10n.flashcardExplanationLabel.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.explanation!.trim(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ] else ...[
                          const SizedBox(height: 16),
                          Text(
                            l10n.flashcardShowAnswer,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_showAnswer)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _RatingButton(
                          icon: Icons.replay_rounded,
                          label: l10n.flashcardAgain,
                          onPressed: () => _rate(0),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _RatingButton(
                          icon: Icons.trending_down_rounded,
                          label: l10n.flashcardHard,
                          onPressed: () => _rate(3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _RatingButton(
                          icon: Icons.check_rounded,
                          label: l10n.flashcardGood,
                          onPressed: () => _rate(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _RatingButton(
                          icon: Icons.trending_up_rounded,
                          label: l10n.flashcardEasy,
                          onPressed: () => _rate(5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
