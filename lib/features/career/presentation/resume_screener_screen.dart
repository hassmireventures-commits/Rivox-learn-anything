import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/resume/ats_checker.dart';
import '../../../core/services/resume/resume_review.dart';
import '../../../core/services/resume/resume_service.dart';
import '../../../core/services/resume/resume_template.dart';
import '../../../data/knowledge/document_ingestion_service.dart';
import '../../../shared/design_system/design_system.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../../shared/widgets/dashboard/geometric_wavy_header.dart';

final resumeServiceProvider = Provider<ResumeService>(
  (ref) => ResumeService.withLlm(ref.watch(llmManagerProvider)),
);

/// Free resume screener for someone preparing for a new role: rates the resume
/// out of 10, checks it the way an applicant tracking system does, concludes
/// with what to fix first, and writes an improved version from the review.
class ResumeScreenerScreen extends ConsumerStatefulWidget {
  const ResumeScreenerScreen({super.key});

  @override
  ConsumerState<ResumeScreenerScreen> createState() => _ResumeScreenerScreenState();
}

class _ResumeScreenerScreenState extends ConsumerState<ResumeScreenerScreen> {
  final _role = TextEditingController();
  final _resume = TextEditingController();
  final _jd = TextEditingController();
  bool _showJd = false;
  bool _reviewing = false;
  bool _improving = false;
  bool _showTemplate = false;
  ResumeReview? _review;
  GeneratedResume? _improved;

  @override
  void initState() {
    super.initState();
    _resume.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _role.dispose();
    _resume.dispose();
    _jd.dispose();
    super.dispose();
  }

  bool get _canReview =>
      !_reviewing && _resume.text.trim().length >= ResumeService.minChars;

  Future<void> _importFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['txt', 'md', 'pdf'],
    );
    final path = picked?.path;
    if (path == null || !mounted) return;
    try {
      final text = await const DocumentIngestionService().extractTextFromFile(path);
      if (!mounted) return;
      setState(() {
        _resume.text = text.trim();
        _review = null;
        _improved = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.resumeScreenerScanPdfHint('$e')),
        ),
      );
    }
  }

  Future<void> _runReview() async {
    if (!_canReview) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _reviewing = true;
      _review = null;
      _improved = null;
    });
    final review = await ref.read(resumeServiceProvider).review(
          resumeText: _resume.text,
          targetRole: _role.text,
          jobDescription: _jd.text,
        );
    if (!mounted) return;
    setState(() {
      _reviewing = false;
      _review = review;
    });
  }

  Future<void> _runImprove() async {
    final review = _review;
    if (review == null || _improving) return;
    setState(() => _improving = true);
    try {
      final improved = await ref.read(resumeServiceProvider).improve(
            resumeText: _resume.text,
            review: review,
            targetRole: _role.text,
            jobDescription: _jd.text,
          );
      if (!mounted) return;
      setState(() => _improved = improved);
    } catch (e) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        e is AppException ? e : context.l10n.resumeScreenerImproveFailed,
      );
    } finally {
      if (mounted) setState(() => _improving = false);
    }
  }

  Future<void> _copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.resumeScreenerCopied(what))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final review = _review;
    return Scaffold(
      body: Column(
        children: [
          GeometricWavyHeader(
            title: l10n.resumeScreenerTitle,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(RivoxSpace.lg, RivoxSpace.lg, RivoxSpace.lg, 96),
              children: [
                _intro(theme),
                const SizedBox(height: RivoxSpace.lg),
                _inputs(theme),
                if (_reviewing) ...[
                  const SizedBox(height: RivoxSpace.lg),
                  const LinearProgressIndicator(),
                  const SizedBox(height: RivoxSpace.sm),
                  Text(l10n.resumeScreenerReading, style: theme.textTheme.bodyMedium),
                ],
                if (review != null) ...[
                  const SizedBox(height: RivoxSpace.lg),
                  _scoreCard(theme, review),
                  const SizedBox(height: RivoxSpace.lg),
                  _partsCard(theme, review),
                  const SizedBox(height: RivoxSpace.lg),
                  _findingsCard(theme, review),
                  const SizedBox(height: RivoxSpace.lg),
                  _atsCard(theme, review.ats),
                  const SizedBox(height: RivoxSpace.lg),
                  _conclusionCard(theme, review),
                  const SizedBox(height: RivoxSpace.lg),
                  GradientPrimaryButton(
                    label: _improving
                        ? l10n.resumeScreenerWriting
                        : l10n.resumeScreenerImproveButton,
                    icon: Icons.auto_fix_high_rounded,
                    onPressed: _improving ? null : _runImprove,
                  ),
                ],
                if (_improved != null) ...[
                  const SizedBox(height: RivoxSpace.lg),
                  _improvedCard(theme, _improved!, review),
                ],
                const SizedBox(height: RivoxSpace.lg),
                _templateCard(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _intro(ThemeData theme) {
    final l10n = context.l10n;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TonalIcon(Icons.description_rounded),
          const SizedBox(width: RivoxSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.resumeScreenerIntroTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: RivoxSpace.xs),
                Text(
                  l10n.resumeScreenerIntroBody,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputs(ThemeData theme) {
    final l10n = context.l10n;
    final length = _resume.text.trim().length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _role,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.resumeScreenerRoleLabel,
              hintText: l10n.resumeScreenerRoleHint,
            ),
          ),
          const SizedBox(height: RivoxSpace.md),
          TextField(
            controller: _resume,
            minLines: 8,
            maxLines: 14,
            maxLength: ResumeService.maxChars,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: l10n.resumeScreenerResumeLabel,
              alignLabelWithHint: true,
            ),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: _importFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(l10n.resumeScreenerImportFile),
              ),
              const Spacer(),
              if (length > 0)
                TextButton(
                  onPressed: () => setState(() {
                    _resume.clear();
                    _review = null;
                    _improved = null;
                  }),
                  child: Text(l10n.resumeScreenerClear),
                ),
            ],
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showJd = !_showJd),
            icon: Icon(_showJd ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            label: Text(_showJd ? l10n.resumeScreenerHideJd : l10n.resumeScreenerAddJd),
          ),
          if (_showJd) ...[
            TextField(
              controller: _jd,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l10n.resumeScreenerJdLabel,
                helperText: l10n.resumeScreenerJdHelper,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: RivoxSpace.md),
          ],
          GradientPrimaryButton(
            label: _reviewing ? l10n.resumeScreenerReviewing : l10n.resumeScreenerReviewButton,
            icon: Icons.fact_check_rounded,
            onPressed: _canReview ? _runReview : null,
          ),
          if (length > 0 && length < ResumeService.minChars) ...[
            const SizedBox(height: RivoxSpace.sm),
            Text(
              l10n.resumeScreenerMinCharsHint(ResumeService.minChars),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Color _scoreColor(ColorScheme s, double score) {
    if (score >= 7.5) return s.primary;
    if (score >= 5.5) return s.tertiary;
    return s.error;
  }

  RivoxBadgeVariant _verdictVariant(ReviewVerdict v) => switch (v) {
        ReviewVerdict.ready => RivoxBadgeVariant.success,
        ReviewVerdict.almost => RivoxBadgeVariant.info,
        ReviewVerdict.needsWork => RivoxBadgeVariant.warning,
        ReviewVerdict.rewrite => RivoxBadgeVariant.destructive,
      };

  Widget _scoreCard(ThemeData theme, ResumeReview review) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!review.aiReviewed) ...[
            RivoxAlert(
              variant: RivoxAlertVariant.info,
              title: l10n.resumeScreenerOfflineTitle,
              description: l10n.resumeScreenerOfflineBody,
            ),
            const SizedBox(height: RivoxSpace.md),
          ],
          Semantics(
            label: 'Resume rating ${review.overall.toStringAsFixed(1)} out of 10, ${review.verdictLabel}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  review.overall.toStringAsFixed(1),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: _scoreColor(scheme, review.overall),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Text('/ 10', style: theme.textTheme.titleLarge),
                ),
                const Spacer(),
                RivoxBadge(review.verdictLabel, variant: _verdictVariant(review.verdict)),
              ],
            ),
          ),
          const SizedBox(height: RivoxSpace.sm),
          LinearProgressIndicator(
            value: review.overall / 10,
            minHeight: 8,
            borderRadius: BorderRadius.circular(RivoxRadius.sm),
            color: _scoreColor(scheme, review.overall),
          ),
        ],
      ),
    );
  }

  Widget _partsCard(ThemeData theme, ResumeReview review) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.resumeScreenerHowItScores, style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.md),
          for (final d in review.dimensions) ...[
            Row(
              children: [
                Expanded(child: Text(d.label, style: theme.textTheme.titleSmall)),
                Text(
                  '${d.score.toStringAsFixed(1)} / 10',
                  style: theme.textTheme.titleSmall?.copyWith(color: _scoreColor(scheme, d.score)),
                ),
              ],
            ),
            const SizedBox(height: RivoxSpace.xs),
            LinearProgressIndicator(
              value: d.score / 10,
              minHeight: 6,
              borderRadius: BorderRadius.circular(RivoxRadius.sm),
              color: _scoreColor(scheme, d.score),
            ),
            if (d.comment.trim().isNotEmpty) ...[
              const SizedBox(height: RivoxSpace.xs),
              Text(
                d.comment,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: RivoxSpace.md),
          ],
        ],
      ),
    );
  }

  Widget _findingsCard(ThemeData theme, ResumeReview review) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (review.strengths.isNotEmpty) ...[
            Text(l10n.resumeScreenerWhatWorks, style: theme.textTheme.titleMedium),
            const SizedBox(height: RivoxSpace.sm),
            for (final s in review.strengths)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
                    const SizedBox(width: RivoxSpace.sm),
                    Expanded(child: Text(s, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
            const SizedBox(height: RivoxSpace.sm),
          ],
          Text(l10n.resumeScreenerWhatToFix, style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.sm),
          if (review.fixes.isEmpty)
            Text(l10n.resumeScreenerNothingToFix, style: theme.textTheme.bodyMedium)
          else
            for (final f in review.fixes)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RivoxBadge(
                      f.priority == 'high'
                          ? l10n.resumeScreenerPriorityHigh
                          : f.priority == 'medium'
                              ? l10n.resumeScreenerPriorityMedium
                              : l10n.resumeScreenerPriorityLow,
                      variant: f.priority == 'high'
                          ? RivoxBadgeVariant.destructive
                          : f.priority == 'medium'
                              ? RivoxBadgeVariant.warning
                              : RivoxBadgeVariant.secondary,
                    ),
                    const SizedBox(width: RivoxSpace.sm),
                    Expanded(child: Text(f.text, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _atsCard(ThemeData theme, AtsReport ats) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.resumeScreenerAtsCheck, style: theme.textTheme.titleMedium)),
              Text(
                '${ats.score.toStringAsFixed(1)} / 10',
                style: theme.textTheme.titleMedium?.copyWith(color: _scoreColor(scheme, ats.score)),
              ),
            ],
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(
            l10n.resumeScreenerAtsSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: RivoxSpace.md),
          for (final c in ats.checks)
            Padding(
              padding: const EdgeInsets.only(bottom: RivoxSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    c.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 20,
                    color: c.passed ? scheme.primary : scheme.error,
                  ),
                  const SizedBox(width: RivoxSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.label, style: theme.textTheme.titleSmall),
                        Text(
                          c.detail,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (ats.keywordCoverage != null) ...[
            Text(l10n.resumeScreenerKeywords, style: theme.textTheme.titleSmall),
            const SizedBox(height: RivoxSpace.sm),
            Wrap(
              spacing: RivoxSpace.sm,
              runSpacing: RivoxSpace.sm,
              children: [
                for (final k in ats.matchedKeywords)
                  Chip(
                    avatar: Icon(Icons.check_rounded, size: 16, color: scheme.primary),
                    label: Text(k),
                  ),
                for (final k in ats.missingKeywords)
                  Chip(
                    avatar: Icon(Icons.close_rounded, size: 16, color: scheme.error),
                    label: Text(k),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _conclusionCard(ThemeData theme, ResumeReview review) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    final steps = review.nextSteps;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.resumeScreenerConclusion, style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.sm),
          Text(
            '${review.overall.toStringAsFixed(1)} / 10, ${review.verdictLabel}.',
            style: theme.textTheme.titleSmall?.copyWith(color: _scoreColor(scheme, review.overall)),
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(review.summary, style: theme.textTheme.bodyMedium),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            Text(l10n.resumeScreenerDoTheseFirst, style: theme.textTheme.titleSmall),
            const SizedBox(height: RivoxSpace.xs),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.xs),
                child: Text('${i + 1}. ${steps[i].text}', style: theme.textTheme.bodyMedium),
              ),
          ],
        ],
      ),
    );
  }

  Widget _improvedCard(ThemeData theme, GeneratedResume improved, ResumeReview? before) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.resumeScreenerImprovedTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.xs),
          Text(
            before == null
                ? l10n.resumeScreenerAtsSingle(improved.ats.score.toStringAsFixed(1))
                : l10n.resumeScreenerAtsCompare(
                    before.ats.score.toStringAsFixed(1),
                    improved.ats.score.toStringAsFixed(1),
                  ),
            style: theme.textTheme.titleSmall?.copyWith(color: _scoreColor(scheme, improved.ats.score)),
          ),
          const SizedBox(height: RivoxSpace.sm),
          RivoxAlert(
            variant: RivoxAlertVariant.warning,
            title: l10n.resumeScreenerVerifyTitle,
            description: l10n.resumeScreenerVerifyBody,
          ),
          if (improved.changes.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            Text(l10n.resumeScreenerWhatChanged, style: theme.textTheme.titleSmall),
            const SizedBox(height: RivoxSpace.xs),
            for (final c in improved.changes)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.xs),
                child: Text('- $c', style: theme.textTheme.bodyMedium),
              ),
          ],
          const SizedBox(height: RivoxSpace.md),
          Container(
            padding: const EdgeInsets.all(RivoxSpace.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(RivoxRadius.md),
            ),
            child: SelectableText(improved.text, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: RivoxSpace.md),
          Wrap(
            spacing: RivoxSpace.sm,
            children: [
              OutlinedButton.icon(
                onPressed: () => _copy(improved.text, l10n.resumeScreenerResumeLabelShort),
                icon: const Icon(Icons.copy_rounded),
                label: Text(l10n.resumeScreenerCopy),
              ),
              OutlinedButton.icon(
                onPressed: () => SharePlus.instance.share(ShareParams(text: improved.text)),
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(l10n.resumeScreenerShare),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  _resume.text = improved.text;
                  _review = null;
                  _improved = null;
                }),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l10n.resumeScreenerReviewVersion),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _templateCard(ThemeData theme) {
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TonalIcon(Icons.article_rounded),
              const SizedBox(width: RivoxSpace.md),
              Expanded(child: Text(l10n.resumeScreenerTemplateTitle, style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: _showTemplate
                    ? l10n.resumeScreenerHideTemplate
                    : l10n.resumeScreenerShowTemplate,
                onPressed: () => setState(() => _showTemplate = !_showTemplate),
                icon: Icon(_showTemplate ? Icons.expand_less_rounded : Icons.expand_more_rounded),
              ),
            ],
          ),
          Text(
            l10n.resumeScreenerTemplateSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (_showTemplate) ...[
            const SizedBox(height: RivoxSpace.md),
            for (final rule in ResumeTemplate.rules)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.xs),
                child: Text('- $rule', style: theme.textTheme.bodyMedium),
              ),
            const SizedBox(height: RivoxSpace.md),
            Container(
              padding: const EdgeInsets.all(RivoxSpace.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(RivoxRadius.md),
              ),
              child: SelectableText(
                ResumeTemplate.text,
                style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: RivoxSpace.sm),
            OutlinedButton.icon(
              onPressed: () => _copy(ResumeTemplate.text, l10n.resumeScreenerTemplateLabelShort),
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.resumeScreenerCopyTemplate),
            ),
          ],
        ],
      ),
    );
  }
}
