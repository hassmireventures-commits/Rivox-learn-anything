import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/error/app_exception.dart';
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
          content: Text(
            '$e. A PDF made from a scan has no text to read: paste the text instead.',
          ),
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
        e is AppException ? e : 'The improved resume could not be written right now. Try again, or use the template below.',
      );
    } finally {
      if (mounted) setState(() => _improving = false);
    }
  }

  Future<void> _copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what copied')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final review = _review;
    return Scaffold(
      body: Column(
        children: [
          GeometricWavyHeader(
            title: 'Resume screener',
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
                  Text('Reading your resume...', style: theme.textTheme.bodyMedium),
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
                    label: _improving ? 'Writing your resume...' : 'Create an improved resume',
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
                Text('Prepare for a new role', style: theme.textTheme.titleMedium),
                const SizedBox(height: RivoxSpace.xs),
                Text(
                  'Free. Get your resume rated out of 10, checked the way an ATS reads it, '
                  'and rewritten from the review.',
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
    final length = _resume.text.trim().length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _role,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Role you are aiming for (optional)',
              hintText: 'For example: Credit Analyst',
            ),
          ),
          const SizedBox(height: RivoxSpace.md),
          TextField(
            controller: _resume,
            minLines: 8,
            maxLines: 14,
            maxLength: ResumeService.maxChars,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Your resume (paste the text)',
              alignLabelWithHint: true,
            ),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: _importFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Import a file'),
              ),
              const Spacer(),
              if (length > 0)
                TextButton(
                  onPressed: () => setState(() {
                    _resume.clear();
                    _review = null;
                    _improved = null;
                  }),
                  child: const Text('Clear'),
                ),
            ],
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showJd = !_showJd),
            icon: Icon(_showJd ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            label: Text(_showJd ? 'Hide the job description' : 'Add a job description (optional)'),
          ),
          if (_showJd) ...[
            TextField(
              controller: _jd,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Job description',
                helperText: 'Paste the posting to check your resume against its words.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: RivoxSpace.md),
          ],
          GradientPrimaryButton(
            label: _reviewing ? 'Reviewing...' : 'Review my resume',
            icon: Icons.fact_check_rounded,
            onPressed: _canReview ? _runReview : null,
          ),
          if (length > 0 && length < ResumeService.minChars) ...[
            const SizedBox(height: RivoxSpace.sm),
            Text(
              'Paste more of your resume: at least ${ResumeService.minChars} characters are needed.',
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
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!review.aiReviewed) ...[
            const RivoxAlert(
              variant: RivoxAlertVariant.info,
              title: 'Offline check',
              description:
                  'The AI review was not available, so this score comes from the measured checks only. '
                  'Run it again when you are online for a read of the content itself.',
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
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How it scores', style: theme.textTheme.titleMedium),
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
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (review.strengths.isNotEmpty) ...[
            Text('What works', style: theme.textTheme.titleMedium),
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
          Text('What to fix', style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.sm),
          if (review.fixes.isEmpty)
            Text('Nothing left to fix.', style: theme.textTheme.bodyMedium)
          else
            for (final f in review.fixes)
              Padding(
                padding: const EdgeInsets.only(bottom: RivoxSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RivoxBadge(
                      f.priority == 'high'
                          ? 'High'
                          : f.priority == 'medium'
                              ? 'Medium'
                              : 'Low',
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
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('ATS check', style: theme.textTheme.titleMedium)),
              Text(
                '${ats.score.toStringAsFixed(1)} / 10',
                style: theme.textTheme.titleMedium?.copyWith(color: _scoreColor(scheme, ats.score)),
              ),
            ],
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(
            'Measured from your text, the same way every time.',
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
            Text('Keywords from the role', style: theme.textTheme.titleSmall),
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
    final scheme = theme.colorScheme;
    final steps = review.nextSteps;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Conclusion', style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.sm),
          Text(
            'Rating: ${review.overall.toStringAsFixed(1)} / 10, ${review.verdictLabel}.',
            style: theme.textTheme.titleSmall?.copyWith(color: _scoreColor(scheme, review.overall)),
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(review.summary, style: theme.textTheme.bodyMedium),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            Text('Do these first', style: theme.textTheme.titleSmall),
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
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your improved resume', style: theme.textTheme.titleMedium),
          const SizedBox(height: RivoxSpace.xs),
          Text(
            before == null
                ? 'ATS check of this version: ${improved.ats.score.toStringAsFixed(1)} / 10.'
                : 'ATS check: ${before.ats.score.toStringAsFixed(1)} before, ${improved.ats.score.toStringAsFixed(1)} now (out of 10).',
            style: theme.textTheme.titleSmall?.copyWith(color: _scoreColor(scheme, improved.ats.score)),
          ),
          const SizedBox(height: RivoxSpace.sm),
          const RivoxAlert(
            variant: RivoxAlertVariant.warning,
            title: 'Check every line before you send it',
            description:
                'Where you see [add number], add your real figure. Keep nothing that is not true. '
                'Then run the review again to see the new rating.',
          ),
          if (improved.changes.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            Text('What changed', style: theme.textTheme.titleSmall),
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
                onPressed: () => _copy(improved.text, 'Resume'),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy'),
              ),
              OutlinedButton.icon(
                onPressed: () => SharePlus.instance.share(ShareParams(text: improved.text)),
                icon: const Icon(Icons.ios_share_rounded),
                label: const Text('Share'),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  _resume.text = improved.text;
                  _review = null;
                  _improved = null;
                }),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Review this version'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _templateCard(ThemeData theme) {
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TonalIcon(Icons.article_rounded),
              const SizedBox(width: RivoxSpace.md),
              Expanded(child: Text('Common ATS template', style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: _showTemplate ? 'Hide the template' : 'Show the template',
                onPressed: () => setState(() => _showTemplate = !_showTemplate),
                icon: Icon(_showTemplate ? Icons.expand_less_rounded : Icons.expand_more_rounded),
              ),
            ],
          ),
          Text(
            'The one-column layout that every applicant tracking system reads correctly.',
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
              onPressed: () => _copy(ResumeTemplate.text, 'Template'),
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy the template'),
            ),
          ],
        ],
      ),
    );
  }
}
