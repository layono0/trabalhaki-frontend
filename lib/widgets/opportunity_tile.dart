import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'cached_avatar_image.dart';

class OpportunityTile extends StatelessWidget {
  final String title;
  final String company;
  final String logo;
  final String detail;
  final String? supporting;
  final VoidCallback onTap;
  final IconData icon;
  final Widget? trailing;

  const OpportunityTile({
    super.key,
    required this.title,
    required this.company,
    required this.logo,
    required this.detail,
    required this.onTap,
    this.supporting,
    this.icon = LucideIcons.arrowUpRight,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 44,
                  height: 44,
                  color: colors.surfaceMuted,
                  child: CachedAvatarImage(
                    url: logo,
                    fit: BoxFit.cover,
                    fallback: Icon(
                      LucideIcons.building,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.isDark ? colors.accent : colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (supporting != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        supporting!,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(
                    icon,
                    size: 20,
                    color: colors.isDark ? colors.accent : colors.primary,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
