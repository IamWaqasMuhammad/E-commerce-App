import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    required this.avatarUrl,
    required this.photoBytes,
    required this.isUploading,
    required this.onTap,
  });

  final String initials;
  final String avatarUrl;
  final Uint8List? photoBytes;
  final bool isUploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fallback = Center(
      child: Text(
        initials,
        style: theme.textTheme.titleLarge?.copyWith(color: colors.onPrimary),
      ),
    );
    final bytes = photoBytes;
    final uri = Uri.tryParse(avatarUrl);
    final Widget picture;
    if (bytes != null) {
      picture = Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
      picture = Image.network(
        uri.toString(),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      picture = fallback;
    }

    final avatar = SizedBox.square(
      dimension: 64,
      child: Material(
        color: colors.primary,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isUploading ? null : onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              picture,
              if (isUploading)
                Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      color: colors.onPrimary,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else if (onTap != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: colors.surface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 15,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return avatar;
    return Tooltip(
      message: isUploading ? 'Uploading profile photo' : 'Change profile photo',
      child: avatar,
    );
  }
}
