import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../data/local/models/flashcard.dart';
import '../../../data/local/repositories/flashcard_repository.dart';
import '../../../shared/design_system/rivox_button.dart';
import '../../../shared/design_system/rivox_empty_state.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_state_view.dart';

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
  int _reviewedCount = 0;
  bool _showAnswer = false;
  bool _loading = true;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      var goalMode = widget.goalMode ?? '';
      if (goalMode.isEmpty) {
        final profile =
            await ref.read(learnerRepositoryProvider).getOrCreateProfile();
        goalMode = profile.goalMode;
      }
      final cards =
          await ref.read(flashcardRepositoryProvider).getDueCards(goalMode);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _index = 0;
        _reviewedCount = 0;
        _showAnswer = false;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _loading = false;
      });
    }
  }

  Future<void> _rate(int quality) async {
    if (_index >= _cards.length) return;
    final card = _cards[_index];
    await ref.read(flashcardRepositoryProvider).recordReview(card.uuid, quality);
    if (!mounted) return;
    setState(() {
      _index++;
      _reviewedCount++;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final finishedSession = _cards.isNotEmpty && _index >= _cards.length;
    final emptyNoneDue = !_loading && _loadError == null && _cards.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcardsTitle)),
      body: AsyncStateView(
        loading: _loading,
        error: _loadError,
        onRetry: _load,
        isEmpty: emptyNoneDue,
        empty: RivoxEmptyState(
          icon: Icons.style_rounded,
          title: l10n.flashcardsTitle,
          description: l10n.flashcardsEmpty,
          action: RivoxButton(
            label: l10n.flashcardsBackToLearn,
            variant: RivoxButtonVariant.tonal,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/learn'),
          ),
        ),
        child: finishedSession
            ? RivoxEmptyState(
                icon: Icons.check_circle_outline_rounded,
                title: l10n.flashcardsSessionCompleteTitle,
                description: l10n.flashcardsSessionCompleteBody(_reviewedCount),
                action: RivoxButton(
                  label: l10n.flashcardsBackToLearn,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/learn'),
                ),
              )
            : _cards.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.all(RivoxSpace.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${_index + 1} / ${_cards.length}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: RivoxSpace.md),
                        Expanded(
                          child: Semantics(
                            button: !_showAnswer,
                            label: _showAnswer
                                ? null
                                : l10n.flashcardShowAnswer,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _showAnswer
                                  ? null
                                  : () => setState(() => _showAnswer = true),
                              child: AppCard(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _cards[_index].front,
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      if (_showAnswer) ...[
                                        const SizedBox(height: RivoxSpace.xl),
                                        Divider(
                                          color: theme.colorScheme.outlineVariant,
                                        ),
                                        const SizedBox(height: RivoxSpace.xl),
                                        Text(
                                          _cards[_index].back,
                                          style: theme.textTheme.bodyLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: RivoxSpace.lg),
                                        Text(
                                          SpacedRepetition.scheduleCaption(
                                            easeFactor: _cards[_index].easeFactor,
                                            intervalDays:
                                                _cards[_index].intervalDays,
                                            repetitions:
                                                _cards[_index].repetitions,
                                          ),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        if ((_cards[_index].explanation ?? '')
                                            .trim()
                                            .isNotEmpty) ...[
                                          const SizedBox(height: RivoxSpace.lg),
                                          Text(
                                            l10n.flashcardExplanationLabel
                                                .toUpperCase(),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: RivoxSpace.sm),
                                          Text(
                                            _cards[_index].explanation!.trim(),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                              height: 1.4,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ] else ...[
                                        const SizedBox(height: RivoxSpace.lg),
                                        RivoxButton(
                                          label: l10n.flashcardShowAnswer,
                                          variant: RivoxButtonVariant.tonal,
                                          onPressed: () => setState(
                                            () => _showAnswer = true,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: RivoxSpace.lg),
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
                                  const SizedBox(width: RivoxSpace.md),
                                  Expanded(
                                    child: _RatingButton(
                                      icon: Icons.trending_down_rounded,
                                      label: l10n.flashcardHard,
                                      onPressed: () => _rate(3),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: RivoxSpace.md),
                              Row(
                                children: [
                                  Expanded(
                                    child: _RatingButton(
                                      icon: Icons.check_rounded,
                                      label: l10n.flashcardGood,
                                      onPressed: () => _rate(4),
                                    ),
                                  ),
                                  const SizedBox(width: RivoxSpace.md),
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
