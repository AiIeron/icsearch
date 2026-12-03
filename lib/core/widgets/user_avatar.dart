import 'package:material_ui/material_ui.dart';

import 'responsive_shell.dart';

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.size = 44,
    this.backgroundColor = const Color(0xFFD9D9D9),
    this.iconColor = const Color(0xFF525252),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = photoUrl?.trim() ?? '';
    final hasPhoto = trimmed.isNotEmpty;
    final dataBytes =
        hasPhoto ? ProofImageView.decodeDataUri(trimmed) : null;

    Widget imageWidget;
    if (!hasPhoto) {
      imageWidget = _fallbackIcon();
    } else if (dataBytes != null) {
      imageWidget = Image.memory(
        dataBytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackIcon(),
      );
    } else {
      imageWidget = Image.network(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackIcon(),
      );
    }

    final avatar = ClipOval(
      child: Container(
        width: size,
        height: size,
        color: backgroundColor,
        child: imageWidget,
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }

  Widget _fallbackIcon() {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: size * 0.56,
        color: iconColor,
      ),
    );
  }
}
