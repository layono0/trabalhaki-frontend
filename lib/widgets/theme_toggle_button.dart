import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/theme_controller.dart';
import '../theme/app_theme.dart';

/// Compact Sun/Moon icon button that toggles between Light and Dark mode.
class ThemeToggleButton extends StatelessWidget {
  final Color? iconColor;

  const ThemeToggleButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = ThemeController.instance.isDarkFor(context);
    return IconButton(
      tooltip: isDark ? 'Alternar para modo claro' : 'Alternar para modo escuro',
      onPressed: () => ThemeController.instance.toggleDarkMode(context),
      icon: Icon(
        isDark ? LucideIcons.sun : LucideIcons.moon,
        size: 20,
        color: iconColor ?? colors.textSecondary,
      ),
    );
  }
}
