import 'dart:typed_data';

import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/features/profile/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Customer identity card with avatar monogram, tier badge, edit trigger, and quick counters.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.wishlistCount,
    required this.cartCount,
    required this.orderCount,
    required this.onEditTap,
    required this.onWishlistTap,
    required this.onCartTap,
    this.onOrdersTap,
    this.photoBytes,
    this.isUploadingPhoto = false,
    this.onPhotoTap,
  });

  final UserModel user;
  final int wishlistCount;
  final int cartCount;
  final int orderCount;
  final VoidCallback onEditTap;
  final VoidCallback onWishlistTap;
  final VoidCallback onCartTap;
  final VoidCallback? onOrdersTap;
  final Uint8List? photoBytes;
  final bool isUploadingPhoto;
  final VoidCallback? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final badgeBg = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight;
    final badgeFg = isDark
        ? AppColors.darkPrimaryAccent
        : AppColors.primaryDark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ProfileAvatar(
                initials: user.initials,
                avatarUrl: user.avatarUrl,
                photoBytes: photoBytes,
                isUploading: isUploadingPhoto,
                onTap: onPhotoTap,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.memberTier.trim().isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          user.memberTier,
                          style: AppTextStyles.semiBold14.copyWith(
                            fontSize: 9,
                            letterSpacing: 1.4,
                            color: badgeFg,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bold20.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regular12.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: onEditTap,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Edit',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 12,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (user.location.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: secondaryColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    user.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.regular12.copyWith(
                      color: secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'WISHLIST',
                  value: '$wishlistCount',
                  onTap: onWishlistTap,
                ),
              ),
              Container(width: 1, height: 32, color: borderColor),
              Expanded(
                child: _StatTile(
                  label: 'IN BAG',
                  value: '$cartCount',
                  onTap: onCartTap,
                ),
              ),
              Container(width: 1, height: 32, color: borderColor),
              Expanded(
                child: _StatTile(
                  label: 'ORDERS',
                  value: '$orderCount',
                  onTap: onOrdersTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.bold20.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.medium12.copyWith(
                fontSize: 10,
                letterSpacing: 1.2,
                color: secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
