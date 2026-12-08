import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_constants.dart';

/// Turns a `learnanything://<route>` link into an in-app location, or returns
/// null when [uri] is not a custom-scheme link (a plain in-app location).
///
/// Android hands the whole link to the router, which reads the first segment
/// as the URI host: `learnanything://quiz/create` has host `quiz` and path
/// `/create`. Without this fold the router finds no route and shows
/// "Page not found". Both forms resolve to the same location:
/// - `learnanything://quiz/create?topic=x`  -> `/quiz/create?topic=x`
/// - `learnanything:///quiz/create?topic=x` -> `/quiz/create?topic=x`
String? customSchemeLocation(Uri uri) {
  if (uri.scheme != AppConstants.deepLinkScheme) return null;
  final raw = uri.host.isNotEmpty
      ? '/${uri.host}${uri.path}'
      : (uri.path.startsWith('/') ? uri.path : '/${uri.path}');
  var path = raw.replaceAll(RegExp(r'/+'), '/');
  if (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  if (path.isEmpty || path == '/') path = '/dashboard';
  return uri.hasQuery ? '$path?${uri.query}' : path;
}

/// Handles `learnanything://...` cold starts and warm links.
class DeepLinkHandler {
  DeepLinkHandler._();
  static final instance = DeepLinkHandler._();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  GoRouter? _router;

  void bindRouter(GoRouter router) {
    _router = router;
  }

  Future<void> start() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        _open(initial);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('DeepLink initial: $e');
    }
    await _sub?.cancel();
    _sub = _appLinks.uriLinkStream.listen(
      _open,
      onError: (e) {
        if (kDebugMode) debugPrint('DeepLink stream: $e');
      },
    );
  }

  static const Set<String> _tabRoutes = {
    '/dashboard',
    '/ask',
    '/learn',
    '/you',
  };

  static bool isTabLocation(String location) {
    final path = Uri.parse(location).path;
    return _tabRoutes.contains(path);
  }

  @visibleForTesting
  void handleUriForTest(Uri uri) => _open(uri);

  void _open(Uri uri) {
    final router = _router;
    if (router == null) return;
    final location = customSchemeLocation(uri);
    if (location == null) return;
    if (isTabLocation(location)) {
      router.go(location);
    } else {
      router.push(location);
    }
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
