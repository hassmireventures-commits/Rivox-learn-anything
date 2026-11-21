import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/services/learning_news.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../shared/widgets/dashboard/geometric_wavy_header.dart';

/// A news story shown inside the app. Only web pages (http and https) load;
/// other schemes a page tries to open (app links, intents) are blocked. If the
/// page cannot load, the learner can choose to open it in the browser.
class NewsReaderScreen extends StatefulWidget {
  const NewsReaderScreen({super.key, required this.url, this.title = ''});

  final String url;
  final String title;

  @override
  State<NewsReaderScreen> createState() => _NewsReaderScreenState();
}

class _NewsReaderScreenState extends State<NewsReaderScreen> {
  WebViewController? _controller;
  int _progress = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!isReadableNewsUrl(widget.url)) {
      _failed = true;
      return;
    }
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _failed = false);
          },
          onWebResourceError: (e) {
            // Only a failure of the page itself, not of an image or script on it.
            if (e.isForMainFrame ?? true) {
              if (mounted) setState(() => _failed = true);
            }
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            final ok =
                uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
            return ok ? NavigationDecision.navigate : NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url.trim()));
  }

  Future<void> _openInBrowser() async {
    final uri = Uri.tryParse(widget.url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = _controller;
    return Scaffold(
      body: Column(
        children: [
          GeometricWavyHeader(
            title: widget.title.trim().isEmpty ? 'In the news' : widget.title,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/dashboard'),
            ),
          ),
          if (controller != null && !_failed && _progress < 100)
            LinearProgressIndicator(value: _progress == 0 ? null : _progress / 100),
          Expanded(
            child: _failed || controller == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(RivoxSpace.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'This story could not be loaded here.',
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: RivoxSpace.lg),
                          if (isReadableNewsUrl(widget.url))
                            OutlinedButton.icon(
                              onPressed: _openInBrowser,
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text('Open in browser'),
                            ),
                        ],
                      ),
                    ),
                  )
                : WebViewWidget(controller: controller),
          ),
        ],
      ),
    );
  }
}
