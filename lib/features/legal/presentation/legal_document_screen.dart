import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/guidance/external_link_confirm_dialog.dart';

class LegalDocumentScreen extends StatefulWidget {
  const LegalDocumentScreen({super.key, required this.documentId});

  final String documentId;

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  String? _markdown;
  String? _updatedAt;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final manifestRaw =
          await rootBundle.loadString('assets/legal/legal_manifest.json');
      final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
      final docs = manifest['documents'] as Map<String, dynamic>;
      final doc = docs[widget.documentId] as Map<String, dynamic>?;
      if (doc == null) {
        if (!mounted) return;
        setState(() {
          _error = NotFoundException(context.l10n.legalDocNotFound);
          _loading = false;
        });
        return;
      }
      final updatedAt = manifest['updatedAt'] as String?;
      final asset = doc['asset'] as String;
      final content = await rootBundle.loadString(asset);
      if (!mounted) return;
      setState(() {
        _updatedAt = updatedAt;
        _markdown = content;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  String _title(AppLocalizations l10n) => switch (widget.documentId) {
        'privacy' => l10n.legalPrivacyTitle,
        'terms' => l10n.legalTermsTitle,
        _ => widget.documentId,
      };

  Future<void> _openLink(String? href, String text) async {
    if (href == null || href.trim().isEmpty) return;
    final uri = Uri.tryParse(href.trim());
    if (uri == null || !uri.hasScheme) return;
    if (uri.scheme != 'https' && uri.scheme != 'http' && uri.scheme != 'mailto') {
      return;
    }
    final label = uri.host.isNotEmpty ? uri.host : text;
    await confirmAndLaunchExternalUrl(
      context,
      providerName: label.isEmpty ? href : label,
      url: uri,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_title(l10n))),
      body: AsyncStateView(
        loading: _loading,
        error: _error,
        onRetry: _load,
        isEmpty: _markdown == null,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: RivoxSize.maxReadingWidth),
            child: ListView(
              padding: const EdgeInsets.all(RivoxSpace.xl),
              children: [
                if (_updatedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: RivoxSpace.lg),
                    child: Text(
                      l10n.legalLastUpdated(_updatedAt!),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                MarkdownBody(
                  data: _markdown ?? '',
                  onTapLink: (text, href, _) => _openLink(href, text),
                  styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                    h1: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                    h2: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                    p: theme.textTheme.bodyMedium,
                    a: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
