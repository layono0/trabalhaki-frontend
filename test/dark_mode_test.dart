import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fluttertrabalhaki/screens/auth_screen.dart';
import 'package:fluttertrabalhaki/services/theme_controller.dart';
import 'package:fluttertrabalhaki/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ThemeController.instance.resetForTest(ThemeMode.light);
  });

  testWidgets('ThemeToggleButton switches AuthScreen between Light and Dark palettes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: ThemeController.instance,
        builder: (context, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeController.instance.themeMode,
          home: AuthScreen(onNavigate: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initially light
    Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.background);

    // Tap dark mode toggle
    final darkToggle = find.byTooltip('Alternar para modo escuro');
    expect(darkToggle, findsOneWidget);
    await tester.tap(darkToggle);
    await tester.pumpAndSettle();

    expect(ThemeController.instance.themeMode, ThemeMode.dark);
    scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppDarkColors.background);

    // Tap again to switch back to light
    final lightToggle = find.byTooltip('Alternar para modo claro');
    expect(lightToggle, findsOneWidget);
    await tester.tap(lightToggle);
    await tester.pumpAndSettle();

    expect(ThemeController.instance.themeMode, ThemeMode.light);
    scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.background);
  });

  test('ThemeController persists and restores dark theme mode', () async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.instance.setThemeMode(ThemeMode.dark);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('trabalhaki_theme_mode'), 'dark');

    ThemeController.instance.resetForTest(ThemeMode.light);
    await ThemeController.instance.init();
    expect(ThemeController.instance.themeMode, ThemeMode.dark);
  });
}
