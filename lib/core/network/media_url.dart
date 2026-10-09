import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

/// Resolves an uploaded file's URL (post photos, profile pictures) against
/// the current backend.
///
/// The backend stores absolute URLs built from the host that received the
/// upload, so files uploaded before a domain change still point at the old
/// host. Uploads are always served by the backend itself at `/uploads/...`,
/// so any such URL (absolute or relative) is rebuilt on [apiBaseUrl]. Other
/// URLs are returned unchanged.
String resolveMediaUrl(String url, {required String apiBaseUrl}) {
  final trimmed = url.trim();
  final uri = Uri.tryParse(trimmed);
  if (trimmed.isEmpty || uri == null) return trimmed;
  final path = uri.path.startsWith('/') ? uri.path : '/${uri.path}';
  if (!path.startsWith('/uploads/')) return trimmed;
  final base = apiBaseUrl.endsWith('/')
      ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
      : apiBaseUrl;
  return '$base$path${uri.hasQuery ? '?${uri.query}' : ''}';
}

/// [resolveMediaUrl] bound to the configured backend (null becomes `''`).
final mediaUrlResolverProvider = Provider<String Function(String?)>((ref) {
  final apiBaseUrl = ref.watch(appConfigProvider).apiBaseUrl;
  return (url) => resolveMediaUrl(url ?? '', apiBaseUrl: apiBaseUrl);
});
