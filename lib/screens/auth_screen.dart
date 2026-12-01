import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/theme_toggle_button.dart';

class AuthScreen extends StatelessWidget {
  final void Function(String screen) onNavigate;

  const AuthScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 40,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top brand header + Theme Toggle
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TrabalhakiBrandMark(iconSize: 38, fontSize: 22),
                      ThemeToggleButton(),
                    ],
                  ),

                  // Vibrant, concrete job-card preview (replaces empty blurred blobs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: _WelcomeJobPreviewCard(),
                  ),

                  // Bottom copy & actions
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vagas com salário aberto.\nMatch direto com quem contrata.',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: colors.heading,
                          height: 1.12,
                          letterSpacing: -0.9,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Veja a compatibilidade explicada em cada vaga e dê interesse apenas nas oportunidades que fazem sentido para você.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: () => onNavigate('login'),
                          child: const Text('Entrar'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => onNavigate('signup'),
                          child: const Text('Criar conta'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeJobPreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Subtle tilted backing card to evoke the swipe deck rhythm
        Positioned(
          top: 10,
          left: 12,
          right: 12,
          bottom: -10,
          child: Transform.rotate(
            angle: 2.2 * math.pi / 180,
            child: Container(
              decoration: BoxDecoration(
                color: colors.isDark ? colors.surfaceMuted : AppColors.ink,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: colors.isDark ? Border.all(color: colors.borderStrong) : null,
              ),
            ),
          ),
        ),
        // Front realistic preview card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: colors.borderStrong),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: colors.isDark ? 0.4 : 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.isDark ? colors.primary : AppColors.ink,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'NP',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nuvem Pay',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.heading,
                            ),
                          ),
                          Text(
                            'Exemplo de vaga',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.slidersHorizontal,
                          size: 13,
                          color: colors.secondaryText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '94% compatível',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Pessoa Desenvolvedora Flutter Pleno',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: colors.heading,
                  height: 1.2,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'R\$ 8.500 — R\$ 11.000 /mês',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: colors.secondaryText,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _previewChip(colors, LucideIcons.mapPin, 'Remoto'),
                  _previewChip(colors, LucideIcons.briefcase, 'CLT'),
                  _skillChip(colors, 'Flutter'),
                  _skillChip(colors, 'Dart'),
                  _skillChip(colors, 'REST API'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _previewChip(AppPalette colors, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(AppPalette colors, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colors.isDark ? colors.accent : colors.primary,
        ),
      ),
    );
  }
}
