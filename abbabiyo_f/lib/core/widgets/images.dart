import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/media_url.dart';
import '../theme/app_colors.dart';
import '../utils/extensions.dart';

/// Network image with a tonal placeholder and a graceful error state.
/// Empty or null URLs render the placeholder (the backend uses `''` for
/// "no image"). Uploaded files are loaded from the current backend (see
/// [resolveMediaUrl]).
class AppNetworkImage extends ConsumerWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.placeholderIcon = Icons.image_outlined,
  });

  final String? url;
  final BoxFit fit;
  final String? semanticLabel;
  final IconData placeholderIcon;

  static bool hasImage(String? url) =>
      url != null && url.trim().isNotEmpty && url.startsWith('http');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolved = ref.watch(mediaUrlResolverProvider)(url);
    if (!hasImage(resolved)) return _Placeholder(icon: placeholderIcon);
    return Image.network(
      resolved,
      fit: fit,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      frameBuilder: (context, child, frame, synchronous) {
        if (synchronous) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 250),
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Stack(
              fit: StackFit.expand,
              children: [
                _Placeholder(icon: placeholderIcon),
                child,
              ],
            ),
      errorBuilder: (_, _, _) =>
          _Placeholder(icon: Icons.broken_image_outlined),
    );
  }
}

/// Image from a local file path (picked photos, saved diagnoses).
class AppFileImage extends StatelessWidget {
  const AppFileImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String path;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(path),
      fit: fit,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      cacheWidth: 1200,
      errorBuilder: (_, _, _) =>
          const _Placeholder(icon: Icons.broken_image_outlined),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.surfaceContainerHighest,
      child: Center(
        child: Icon(icon, color: context.colors.onSurfaceVariant, size: 32),
      ),
    );
  }
}

/// Circular avatar: the profile picture when available, otherwise initials.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 20,
  });

  final String name;
  final String? imageUrl;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final initials = name.initials;
    final url = ref.watch(mediaUrlResolverProvider)(imageUrl);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        foregroundImage: AppNetworkImage.hasImage(url)
            ? NetworkImage(url)
            : null,
        onForegroundImageError: AppNetworkImage.hasImage(url)
            ? (_, _) {}
            : null,
        child: initials.isEmpty
            ? Icon(Icons.person_rounded, size: radius)
            : Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.75,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

/// The AbbAbiyo logo assets.
abstract final class BrandAssets {
  static const logo = 'assets/images/logo.png';
  static const logoMark = 'assets/images/logo_mark.png';
  static const aiAvatar = 'assets/images/ai_avatar.png';
  static const welcomeHero = 'assets/images/welcome_hero.jpg';
  static const maizeSeedlings = 'assets/images/maize_seedlings.jpg';
  static const greenHighlands = 'assets/images/green_highlands.jpg';
  static const goldenField = 'assets/images/golden_field.jpg';
}

/// The gold-on-navy AbbAbiyo monogram (rounded square).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72, this.full = false});

  final double size;

  /// Full logo with the "ABBABIYO" wordmark instead of the monogram only.
  final bool full;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandNavy.withValues(alpha: 0.25),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Image.asset(
        full ? BrandAssets.logo : BrandAssets.logoMark,
        width: size,
        height: size,
        semanticLabel: 'AbbAbiyo',
      ),
    );
  }
}
