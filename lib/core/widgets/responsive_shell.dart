import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Centers the phone-sized ICSearch layout on desktop web browsers while
/// expanding edge-to-edge on mobile screens.
class ResponsiveShell extends StatelessWidget {
  final Widget child;

  const ResponsiveShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 540) {
      return child;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF0C0B0E) : const Color(0xFFE7E5E5),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}

/// Renders either a network image URL or a base64 data URI cleanly.
class ProofImageView extends StatelessWidget {
  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;

  const ProofImageView({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  static Uint8List? decodeDataUri(String uri) {
    if (!uri.startsWith('data:')) return null;
    final commaIdx = uri.indexOf(',');
    if (commaIdx == -1) return null;
    return base64Decode(uri.substring(commaIdx + 1));
  }

  @override
  Widget build(BuildContext context) {
    final dataBytes = decodeDataUri(source);
    if (dataBytes != null) {
      return Image.memory(
        dataBytes,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return Image.network(
      source,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      color: const Color(0xFFE0E0E0),
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image_outlined, size: 32),
    );
  }
}
