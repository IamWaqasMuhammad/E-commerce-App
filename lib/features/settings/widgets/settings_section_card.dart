import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable titled card grouping related settings rows with theme-aware dividers.
class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.eyebrow,
    required this.children,
  });

  final String eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: AppTextStyles.semiBold14.copyWith(
            fontSize: 10,
            letterSpacing: 1.8,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List<Widget>.generate(children.length * 2 - 1, (index) {
              if (index.isOdd) {
                return Divider(height: 1, color: borderColor);
              }
              return children[index ~/ 2];
            }),
          ),
        ),
      ],
    );
  }
}
