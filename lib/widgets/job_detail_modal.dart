import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/job.dart';
import '../theme/app_theme.dart';

class JobDetailModal extends StatelessWidget {
  final Job job;
  final VoidCallback onClose;
  final void Function(Job job) onMatch;

  const JobDetailModal({
    super.key,
    required this.job,
    required this.onClose,
    required this.onMatch,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primaryAccent = colors.isDark ? colors.accent : colors.primary;
    return Container(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Sticky Header
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.background,
                    border: Border(
                      bottom: BorderSide(color: colors.border),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton.outlined(
                        onPressed: onClose,
                        tooltip: 'Fechar detalhes',
                        icon: const Icon(LucideIcons.chevronDown, size: 22),
                      ),
                      Text(
                        'Detalhes da vaga',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.heading,
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Company Logo & Title
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                margin: const EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.lg),
                                  border: Border.all(color: colors.border),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  job.logo,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: colors.surfaceMuted,
                                    child: Icon(
                                      LucideIcons.building,
                                      size: 36,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                job.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: colors.heading,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                job.company,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Full-width Salary Banner (prevents truncation of salary ranges)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.secondarySoft,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: colors.secondaryText
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Icon(
                                  LucideIcons.dollarSign,
                                  size: 20,
                                  color: colors.secondaryText,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Salário',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: colors.secondaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      job.salary,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: colors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Intrinsic 2-column Metadata Tiles (no fixed aspect ratio clipping)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildMetaTile(
                                colors: colors,
                                icon: LucideIcons.mapPin,
                                iconColor: primaryAccent,
                                label: 'Local',
                                value: job.location,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetaTile(
                                colors: colors,
                                icon: LucideIcons.building,
                                iconColor: colors.accent,
                                label: 'Modalidade',
                                value: job.type,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildMetaTile(
                                colors: colors,
                                icon: LucideIcons.briefcase,
                                iconColor: colors.textSecondary,
                                label: 'Contrato',
                                value: job.contract,
                              ),
                            ),
                            if (job.level.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetaTile(
                                  colors: colors,
                                  icon: LucideIcons.layers,
                                  iconColor: primaryAccent,
                                  label: 'Senioridade',
                                  value: job.level,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Explainable Compatibility Section
                        if (job.compatibilityScore != null ||
                            (job.explanation != null &&
                                job.explanation!.isNotEmpty))
                          _buildCompatibilitySection(colors),

                        // About Section
                        _buildSectionHeader(colors, 'Sobre a vaga'),
                        const SizedBox(height: 8),
                        Text(
                          job.description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Requirements
                        if (job.requirements.isNotEmpty) ...[
                          _buildSectionHeader(colors, 'Requisitos'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: job.requirements.map((req) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primarySoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Text(
                                  req,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: primaryAccent,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Benefits
                        if (job.benefits.isNotEmpty) ...[
                          _buildSectionHeader(colors, 'Benefícios'),
                          const SizedBox(height: 12),
                          Column(
                            children: job.benefits.map((ben) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      LucideIcons.checkCircle2,
                                      size: 18,
                                      color: colors.secondaryText,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        ben,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Fixed Bottom Action Button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border(
                    top: BorderSide(color: colors.border),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      onMatch(job);
                      onClose();
                    },
                    icon: const Icon(LucideIcons.heart, size: 19),
                    label: const Text('Tenho interesse'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(AppPalette colors, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: colors.heading,
      ),
    );
  }

  Widget _buildMetaTile({
    required AppPalette colors,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.heading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilitySection(AppPalette colors) {
    final explanation = job.explanation;
    final score = job.compatibilityScore;
    final primaryAccent = colors.isDark ? colors.accent : colors.primary;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    LucideIcons.slidersHorizontal,
                    color: primaryAccent,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Compatibilidade',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: colors.heading,
                    ),
                  ),
                ],
              ),
              if (score != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.secondarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$score% match',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.secondaryText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (explanation != null && explanation.isNotEmpty) ...[
            if (explanation.containsKey('skills'))
              _buildExplanationRow(
                colors: colors,
                icon: LucideIcons.code,
                label: 'Habilidades',
                detail: explanation['skills'].toString(),
              ),
            if (explanation.containsKey('experience'))
              _buildExplanationRow(
                colors: colors,
                icon: LucideIcons.briefcase,
                label: 'Experiência',
                detail: explanation['experience'].toString(),
              ),
            if (explanation.containsKey('salary'))
              _buildExplanationRow(
                colors: colors,
                icon: LucideIcons.dollarSign,
                label: 'Salário',
                detail: explanation['salary'].toString(),
              ),
            if (explanation.containsKey('modality'))
              _buildExplanationRow(
                colors: colors,
                icon: LucideIcons.building,
                label: 'Modalidade',
                detail: explanation['modality'].toString(),
              ),
            if (explanation.containsKey('location'))
              _buildExplanationRow(
                colors: colors,
                icon: LucideIcons.mapPin,
                label: 'Localização',
                detail: explanation['location'].toString(),
              ),
          ] else ...[
            Text(
              'Esta vaga foi recomendada com base nas competências e preferências do seu perfil.',
              style: TextStyle(
                fontSize: 13,
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExplanationRow({
    required AppPalette colors,
    required IconData icon,
    required String label,
    required String detail,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(
              icon,
              size: 15,
              color: colors.isDark ? colors.accent : colors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.heading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
