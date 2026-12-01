import 'dart:io' show File, Platform, Process;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../models/candidate_certificate.dart';
import '../../models/candidate_profile.dart';
import '../../services/api_service.dart';
import '../../services/theme_controller.dart';
import '../../services/viacep_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_messages.dart';
import '../../utils/profanity_filter.dart';
import '../../widgets/cached_avatar_image.dart';
import '../../widgets/smart_skill_input.dart';
import '../../widgets/theme_toggle_button.dart';

const List<String> _brazilStates = [
  'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO', 'MA', 'MT', 'MS',
  'MG', 'PA', 'PB', 'PR', 'PE', 'PI', 'RJ', 'RN', 'RS', 'RO', 'RR', 'SC',
  'SP', 'SE', 'TO',
];

class ProfileTab extends StatefulWidget {
  final VoidCallback onLogout;
  final ApiService? api;

  const ProfileTab({super.key, required this.onLogout, this.api});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  ApiService get _api => widget.api ?? ApiService.instance;
  bool _isLoading = true;
  CandidateProfile? _candidateProfile;
  List<CandidateCertificate> _certificates = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _api.getMyCandidateProfile();
      List<CandidateCertificate> certs = [];
      try {
        certs = await _api.getMyCertificates();
      } catch (_) {
        // Keep profile loading resilient if certificates endpoint is unavailable
      }
      if (mounted) {
        setState(() {
          _candidateProfile = profile;
          _certificates = certs;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage = friendlyErrorMessage(
            e,
            fallback: 'Não foi possível carregar seu perfil. Tente novamente.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPhotoOptionsSheet() {
    if (_candidateProfile == null) return;
    final urlCtrl =
        TextEditingController(text: _candidateProfile!.photoUrl ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (ctx) {
        final colors = ctx.colors;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Foto de Perfil',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colors.heading,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Insira o link da sua foto de perfil (JPEG, PNG ou WEBP):',
                style: TextStyle(fontSize: 14, color: colors.textSecondary),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL da foto',
                  hintText: 'https://...',
                  prefixIcon: Icon(LucideIcons.image, size: 18),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (_candidateProfile!.photoUrl != null &&
                      _candidateProfile!.photoUrl!.isNotEmpty) ...[
                    OutlinedButton(
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await _updatePhotoUrl('');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error,
                        side: BorderSide(color: colors.dangerBorder),
                      ),
                      child: const Text('Remover'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final newUrl = urlCtrl.text.trim();
                        Navigator.of(ctx).pop();
                        await _updatePhotoUrl(newUrl.isNotEmpty ? newUrl : null);
                      },
                      child: const Text('Salvar foto'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updatePhotoUrl(String? photoUrl) async {
    if (_candidateProfile == null) return;
    setState(() => _isLoading = true);
    try {
      final updated = CandidateProfile(
        id: _candidateProfile!.id,
        userId: _candidateProfile!.userId,
        name: _candidateProfile!.name,
        photoUrl: photoUrl,
        desiredRole: _candidateProfile!.desiredRole,
        area: _candidateProfile!.area,
        experienceYears: _candidateProfile!.experienceYears,
        education: _candidateProfile!.education,
        city: _candidateProfile!.city,
        state: _candidateProfile!.state,
        country: _candidateProfile!.country,
        minimumSalaryExpectation: _candidateProfile!.minimumSalaryExpectation,
        preferredModality: _candidateProfile!.preferredModality,
        preferredContractType: _candidateProfile!.preferredContractType,
        completionPercentage: _candidateProfile!.completionPercentage,
        skills: _candidateProfile!.skills,
      );
      final res = await _api.updateCandidateProfile(updated);
      if (mounted) {
        setState(() => _candidateProfile = res);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              photoUrl == ''
                  ? 'Foto removida com sucesso.'
                  : 'Foto atualizada com sucesso.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              friendlyErrorMessage(
                e,
                fallback: 'Não foi possível atualizar sua foto agora.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openEditCandidateScreen() async {
    if (_candidateProfile == null) return;
    final updated = await Navigator.of(context).push<CandidateProfile>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _EditCandidateProfileScreen(
          profile: _candidateProfile!,
          api: _api,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _candidateProfile = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado com sucesso!')),
      );
    }
  }

  Future<void> _openCertificateVerifierSheet() async {
    if (_candidateProfile == null) return;
    final verified = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _CertificateVerifierSheet(
        profile: _candidateProfile!,
        api: _api,
      ),
    );
    if (verified == true && mounted) {
      await _loadProfile();
    }
  }

  Future<void> _deleteCertificate(CandidateCertificate cert) async {
    try {
      await _api.deleteCandidateCertificate(cert.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Certificado removido do perfil.')),
        );
        await _loadProfile();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              friendlyErrorMessage(
                e,
                fallback: 'Não foi possível remover o certificado.',
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primaryAccent = colors.isDark ? colors.accent : colors.primary;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Perfil',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: colors.heading,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Row(
                    children: [
                      const ThemeToggleButton(),
                      if (_candidateProfile != null)
                        IconButton(
                          onPressed: _openEditCandidateScreen,
                          icon: Icon(
                            LucideIcons.pencil,
                            color: primaryAccent,
                            size: 20,
                          ),
                          tooltip: 'Editar Perfil',
                        ),
                      IconButton(
                        onPressed: widget.onLogout,
                        icon: Icon(
                          LucideIcons.logOut,
                          color: colors.textSecondary,
                          size: 22,
                        ),
                        tooltip: 'Sair da conta',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null && _candidateProfile == null)
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Icon(
                        LucideIcons.cloudOff,
                        size: 44,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loadProfile,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                )
              else
                _buildCandidateContent(
                  colors,
                  _candidateProfile ?? const CandidateProfile(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCandidateContent(AppPalette colors, CandidateProfile candidate) {
    final primaryAccent = colors.isDark ? colors.accent : colors.primary;
    return Column(
      children: [
        // Profile Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              // User photo with camera badge
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: colors.surfaceMuted, width: 4),
                      color: colors.isDark ? colors.primary : AppColors.ink,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CachedAvatarImage(
                      url: candidate.avatarUrl,
                      fit: BoxFit.cover,
                      fallback: _buildAvatarFallback(colors, candidate.name),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Alterar foto de perfil',
                    child: InkWell(
                      onTap: _showPhotoOptionsSheet,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                        child: const Icon(
                          LucideIcons.camera,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Name
              Text(
                candidate.name.isNotEmpty ? candidate.name : 'Candidato',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colors.heading,
                ),
              ),
              const SizedBox(height: 4),

              // Role
              Text(
                candidate.role,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: primaryAccent,
                ),
              ),
              const SizedBox(height: 8),

              // Location
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.mapPin,
                    size: 14,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    candidate.location.isNotEmpty
                        ? candidate.location
                        : 'Brasil',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Profile Completion Bar
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Completude do perfil',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.heading,
                          ),
                        ),
                        Text(
                          '${candidate.completionPercentage}%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value:
                            (candidate.completionPercentage / 100).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: colors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Skills Badge Card
        if (candidate.skills.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 16),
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
                    Text(
                      'Competências',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.heading,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        LucideIcons.pencil,
                        size: 16,
                        color: primaryAccent,
                      ),
                      onPressed: _openEditCandidateScreen,
                      tooltip: 'Editar Competências',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: candidate.skills
                      .map((s) {
                        final isVerified = candidate.verifiedSkills.any(
                          (vs) => vs.trim().toLowerCase() == s.trim().toLowerCase(),
                        );
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isVerified
                                ? colors.secondarySoft
                                : colors.primarySoft,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isVerified) ...[
                                Icon(
                                  LucideIcons.shieldCheck,
                                  size: 14,
                                  color: colors.secondaryText,
                                ),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                s,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isVerified
                                      ? colors.secondaryText
                                      : primaryAccent,
                                ),
                              ),
                            ],
                          ),
                        );
                      })
                      .toList(),
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.slidersHorizontal,
                  color: primaryAccent,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Adicione suas competências para melhorar sua compatibilidade com as vagas.',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _openEditCandidateScreen,
                  child: const Text('Adicionar'),
                ),
              ],
            ),
          ),

        // Preferences Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preferências',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: colors.heading,
                ),
              ),
              const SizedBox(height: 12),
              _buildPreferenceRow(
                colors: colors,
                label: 'Pretensão salarial',
                value: candidate.salaryExpectation,
                hasBorder: true,
              ),
              _buildPreferenceRow(
                colors: colors,
                label: 'Modalidade',
                value: candidate.modality,
                hasBorder: true,
              ),
              _buildPreferenceRow(
                colors: colors,
                label: 'Contratação',
                value: candidate.contractType,
                hasBorder: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Appearance (Theme Mode) Card
        _buildAppearanceCard(colors),
        const SizedBox(height: 16),

        // Verificador de Competências (Certificados + Antifraude + Prioridade)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
                        LucideIcons.shieldCheck,
                        size: 20,
                        color: colors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Verificador de Competências',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.heading,
                        ),
                      ),
                    ],
                  ),
                  if (candidate.priorityBonusTotal > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '+${candidate.priorityBonusTotal} pts prioridade',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: colors.secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Envie certificados emitidos por instituições reconhecidas. A análise antifraude confere metadados, emissor e seu nome completo para liberar prioridade nas vagas.',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              if (_certificates.isNotEmpty) ...[
                for (final cert in _certificates)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cert.courseTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.heading,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${cert.institutionName} · Nível ${cert.institutionTier} · +${cert.priorityBonus} pts',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colors.secondaryText,
                                ),
                              ),
                              if (cert.verifiedSkills.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: cert.verifiedSkills
                                      .map(
                                        (sk) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.secondarySoft,
                                            borderRadius: BorderRadius.circular(
                                              AppRadii.sm,
                                            ),
                                          ),
                                          child: Text(
                                            sk,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: colors.secondaryText,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remover certificado',
                          icon: Icon(
                            LucideIcons.trash2,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          onPressed: () => _deleteCertificate(cert),
                        ),
                      ],
                    ),
                  ),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _openCertificateVerifierSheet,
                  icon: const Icon(LucideIcons.fileCheck2, size: 18),
                  label: const Text('Validar novo certificado'),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Confere emissor, titularidade e metadados; não substitui avaliação prática.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: colors.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppearanceCard(AppPalette colors) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final mode = ThemeController.instance.themeMode;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    colors.isDark ? LucideIcons.moon : LucideIcons.sun,
                    size: 18,
                    color: colors.isDark ? colors.accent : colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Aparência',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: colors.heading,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Escolha entre tema claro, escuro ou acompanhar o dispositivo.',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('Sistema'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      icon: Icon(LucideIcons.sun, size: 15),
                      label: Text('Claro'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      icon: Icon(LucideIcons.moon, size: 15),
                      label: Text('Escuro'),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      ThemeController.instance.setThemeMode(selection.first);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreferenceRow({
    required AppPalette colors,
    required String label,
    required String value,
    required bool hasBorder,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: hasBorder
            ? Border(
                bottom: BorderSide(color: colors.border),
              )
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.heading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(AppPalette colors, String name) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'C';
    return Container(
      color: colors.isDark ? colors.primary : AppColors.ink,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Full-screen modal editor replacing the cramped AlertDialog.
class _EditCandidateProfileScreen extends StatefulWidget {
  final CandidateProfile profile;
  final ApiService api;

  const _EditCandidateProfileScreen({
    required this.profile,
    required this.api,
  });

  @override
  State<_EditCandidateProfileScreen> createState() =>
      _EditCandidateProfileScreenState();
}

class _EditCandidateProfileScreenState
    extends State<_EditCandidateProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _salaryCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _eduCtrl;
  late final TextEditingController _cepCtrl;
  late final TextEditingController _cityCtrl;

  late String _selectedModality;
  late String _selectedContract;
  String? _selectedState;
  String? _cepStatus;
  late List<String> _skills;
  final SmartSkillInputController _skillInputController =
      SmartSkillInputController();
  List<String> _popularSkills = const [
    'Java',
    'Spring Boot',
    'Flutter',
    'React',
    'JavaScript',
    'Python',
    'SQL e Bancos de Dados',
    'Atendimento ao Cliente',
  ];
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl = TextEditingController(text: p.name);
    _roleCtrl = TextEditingController(text: p.desiredRole);
    _areaCtrl = TextEditingController(text: p.area);
    _salaryCtrl = TextEditingController(
      text: p.minimumSalaryExpectation != null &&
              p.minimumSalaryExpectation! > 0
          ? p.minimumSalaryExpectation!.toStringAsFixed(0)
          : '',
    );
    _expCtrl = TextEditingController(
      text: p.experienceYears > 0 ? p.experienceYears.toString() : '',
    );
    _eduCtrl = TextEditingController(text: p.education);
    _cepCtrl = TextEditingController();
    _cityCtrl = TextEditingController(text: p.city);

    _selectedModality =
        ['REMOTE', 'HYBRID', 'ONSITE'].contains(p.preferredModality)
            ? p.preferredModality
            : 'REMOTE';
    _selectedContract =
        ['CLT', 'PJ', 'CLT / PJ', 'Estágio'].contains(p.preferredContractType)
            ? p.preferredContractType
            : 'CLT';
    final upperState = p.state.trim().toUpperCase();
    _selectedState = _brazilStates.contains(upperState) ? upperState : null;
    _skills = List<String>.from(p.skills);

    widget.api.searchSkills('', limit: 8).then((items) {
      if (mounted && items.isNotEmpty) {
        setState(() {
          _popularSkills = items.map((e) => e.canonicalName).toList();
        });
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _areaCtrl.dispose();
    _salaryCtrl.dispose();
    _expCtrl.dispose();
    _eduCtrl.dispose();
    _cepCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _addSkill(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    if (!_skills.any((s) => s.toLowerCase() == text.toLowerCase())) {
      setState(() {
        _skills.add(text);
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final profanityChecks = <(String, String)>[
      (_nameCtrl.text, 'nome'),
      (_roleCtrl.text, 'cargo desejado'),
      (_areaCtrl.text, 'área'),
      (_eduCtrl.text, 'formação'),
      (_cityCtrl.text, 'cidade'),
    ];
    for (final (value, label) in profanityChecks) {
      if (containsProfanity(value)) {
        setState(() => _saveError = profanityErrorMessage(label));
        return;
      }
    }

    final pendingSkillText = _skillInputController.pendingText.trim();
    if (pendingSkillText.isNotEmpty && containsProfanity(pendingSkillText)) {
      setState(() => _saveError = profanityErrorMessage('competência'));
      return;
    }

    final finalSkills = List<String>.from(_skills);
    if (pendingSkillText.isNotEmpty) {
      final committed = _skillInputController.commitPending();
      for (final skill in committed) {
        if (!finalSkills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
          finalSkills.add(skill);
        }
      }
    }

    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final updated = CandidateProfile(
        id: widget.profile.id,
        userId: widget.profile.userId,
        name: _nameCtrl.text.trim(),
        photoUrl: widget.profile.photoUrl,
        desiredRole: _roleCtrl.text.trim(),
        area: _areaCtrl.text.trim(),
        experienceYears: int.tryParse(_expCtrl.text.trim()) ?? 0,
        education: _eduCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _selectedState ?? '',
        country: widget.profile.country,
        minimumSalaryExpectation: double.tryParse(_salaryCtrl.text.trim()),
        preferredModality: _selectedModality,
        preferredContractType: _selectedContract,
        completionPercentage: widget.profile.completionPercentage,
        skills: finalSkills,
      );
      final res = await widget.api.updateCandidateProfile(updated);
      if (mounted) {
        Navigator.of(context).pop(res);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (e is ApiException && e.code == 'PROFANITY_DETECTED') {
            _saveError = e.message;
          } else {
            final detail = friendlyErrorMessage(
              e,
              fallback: 'Não foi possível salvar agora.',
            );
            _saveError = '$detail Seus dados foram mantidos; tente novamente.';
          }
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          'Editar Perfil Profissional',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.heading,
          ),
        ),
        leading: IconButton(
          tooltip: 'Fechar',
          icon: const Icon(LucideIcons.x),
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_saveError != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: colors.dangerBg,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: colors.dangerBorder),
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _saveError!,
                          style: TextStyle(
                            color: colors.error,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),

                  _sectionTitle('1. Identificação e objetivo'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Nome completo',
                      errorText: containsProfanity(_nameCtrl.text)
                          ? profanityErrorMessage('nome')
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _roleCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Cargo desejado',
                      errorText: containsProfanity(_roleCtrl.text)
                          ? profanityErrorMessage('cargo desejado')
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _areaCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Área de atuação',
                      errorText: containsProfanity(_areaCtrl.text)
                          ? profanityErrorMessage('área')
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _sectionTitle('2. Experiência e formação'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _expCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Experiência (anos)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _salaryCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Pretensão (R\$)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _eduCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Escolaridade / Formação',
                    ),
                  ),
                  const SizedBox(height: 24),

                  _sectionTitle('3. Localização e formato'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _cepCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'CEP (opcional — preenche cidade e UF)',
                      hintText: '00000-000',
                      helperText: _cepStatus,
                    ),
                    onChanged: (val) async {
                      final digits = val.replaceAll(RegExp(r'\D'), '');
                      if (digits.length == 8) {
                        setState(() => _cepStatus = 'Consultando CEP...');
                        final addr = await ViaCepService.lookupCep(digits);
                        if (!mounted) return;
                        if (addr != null) {
                          setState(() {
                            if (addr.city.isNotEmpty) {
                              _cityCtrl.text = addr.city;
                            }
                            if (_brazilStates.contains(addr.state)) {
                              _selectedState = addr.state;
                            }
                            _cepStatus =
                                'Localização preenchida via ViaCEP (${addr.city}, ${addr.state}).';
                          });
                        } else {
                          setState(() => _cepStatus = null);
                        }
                      } else if (_cepStatus != null) {
                        setState(() => _cepStatus = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _cityCtrl,
                          decoration: const InputDecoration(labelText: 'Cidade'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedState,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'UF'),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('—'),
                            ),
                            for (final uf in _brazilStates)
                              DropdownMenuItem(value: uf, child: Text(uf)),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedState = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedModality,
                    decoration:
                        const InputDecoration(labelText: 'Modalidade preferida'),
                    items: const [
                      DropdownMenuItem(value: 'REMOTE', child: Text('Remoto')),
                      DropdownMenuItem(value: 'HYBRID', child: Text('Híbrido')),
                      DropdownMenuItem(
                        value: 'ONSITE',
                        child: Text('Presencial'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedModality = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedContract,
                    decoration:
                        const InputDecoration(labelText: 'Tipo de contratação'),
                    items: const [
                      DropdownMenuItem(value: 'CLT', child: Text('CLT')),
                      DropdownMenuItem(value: 'PJ', child: Text('PJ')),
                      DropdownMenuItem(
                        value: 'CLT / PJ',
                        child: Text('CLT / PJ'),
                      ),
                      DropdownMenuItem(
                        value: 'Estágio',
                        child: Text('Estágio'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedContract = val);
                    },
                  ),
                  const SizedBox(height: 24),

                  _sectionTitle('4. Competências'),
                  const SizedBox(height: 10),
                  SmartSkillInput(
                    controller: _skillInputController,
                    selectedSkills: _skills,
                    quickSuggestions: _popularSkills,
                    onAddSkill: _addSkill,
                    onRemoveSkill: (skill) =>
                        setState(() => _skills.remove(skill)),
                    searchSkills: (q) => widget.api.searchSkills(q),
                  ),
                ],
              ),
            ),
          ),

          // Sticky bottom save bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Salvando…' : 'Salvar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: context.colors.heading,
      ),
    );
  }
}

class _CertificateVerifierSheet extends StatefulWidget {
  final CandidateProfile profile;
  final ApiService api;

  const _CertificateVerifierSheet({
    required this.profile,
    required this.api,
  });

  @override
  State<_CertificateVerifierSheet> createState() =>
      _CertificateVerifierSheetState();
}

class _CertificateVerifierSheetState extends State<_CertificateVerifierSheet> {
  final TextEditingController _pathCtrl = TextEditingController();
  final TextEditingController _skillCtrl = TextEditingController();
  bool _submitting = false;
  bool _verifiedAtLeastOne = false;
  String? _error;
  CertificateValidationResult? _result;

  @override
  void dispose() {
    _pathCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFileDesktop() async {
    if (kIsWeb || !Platform.isLinux) {
      setState(() {
        _error =
            'Informe o caminho do arquivo PDF/PNG/JPEG abaixo para enviar.';
      });
      return;
    }
    try {
      final res = await Process.run('zenity', [
        '--file-selection',
        '--title=Selecionar certificado (PDF, PNG ou JPEG)',
        '--file-filter=Certificados | *.pdf *.png *.jpg *.jpeg',
      ]);
      if (res.exitCode == 0) {
        final selected = res.stdout.toString().trim();
        if (selected.isNotEmpty) {
          setState(() {
            _pathCtrl.text = selected;
            _error = null;
          });
        }
      }
    } catch (_) {
      setState(() {
        _error = 'Não foi possível abrir o seletor; digite o caminho do arquivo.';
      });
    }
  }

  Future<void> _submitBytes(List<int> bytes, String filename) async {
    setState(() {
      _submitting = true;
      _error = null;
      _result = null;
    });
    try {
      final res = await widget.api.uploadCandidateCertificate(
        fileBytes: bytes,
        filename: filename,
        targetSkill: _skillCtrl.text.trim().isNotEmpty ? _skillCtrl.text.trim() : null,
      );
      if (mounted) {
        setState(() {
          _result = res;
          if (res.accepted) _verifiedAtLeastOne = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = friendlyErrorMessage(
            e,
            fallback: 'Não foi possível validar o certificado agora.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitFromPath() async {
    final path = _pathCtrl.text.trim();
    if (path.isEmpty) {
      setState(() => _error = 'Selecione ou informe o caminho de um arquivo PDF, PNG ou JPEG.');
      return;
    }
    if (kIsWeb) {
      setState(() => _error = 'Leitura por caminho local indisponível na Web.');
      return;
    }
    final file = File(path);
    if (!await file.exists()) {
      setState(() => _error = 'Arquivo não encontrado no caminho informado.');
      return;
    }
    final bytes = await file.readAsBytes();
    final filename = path.split('/').last;
    await _submitBytes(bytes, filename);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final holderName = widget.profile.name.trim().isNotEmpty
        ? widget.profile.name.trim()
        : 'Candidato';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_verifiedAtLeastOne);
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Verificador de Competências',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: colors.heading,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(LucideIcons.x),
                    onPressed: () =>
                        Navigator.of(context).pop(_verifiedAtLeastOne),
                  ),
                ],
              ),
              Text(
                'Titular esperado: $holderName',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.isDark ? colors.accent : colors.primary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _skillCtrl,
                decoration: const InputDecoration(
                  labelText: 'Competência alvo (opcional)',
                  hintText: 'Ex: Java, AWS, Flutter',
                  prefixIcon: Icon(LucideIcons.award, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pathCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Arquivo do certificado',
                        hintText: '/caminho/para/certificado.pdf',
                        prefixIcon: Icon(LucideIcons.fileText, size: 18),
                      ),
                    ),
                  ),
                  if (!kIsWeb && Platform.isLinux) ...[
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _submitting ? null : _pickFileDesktop,
                      icon: const Icon(LucideIcons.folderOpen, size: 16),
                      label: const Text('Escolher'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submitting ? null : _submitFromPath,
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.shieldCheck, size: 18),
                  label: Text(
                    _submitting
                        ? 'Analisando metadados...'
                        : 'Verificar certificado',
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.dangerBg,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: colors.dangerBorder),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: colors.error, fontSize: 13),
                  ),
                ),
              ],
              if (_result != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _result!.accepted
                        ? colors.secondarySoft
                        : colors.dangerBg,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: _result!.accepted
                          ? colors.secondaryText.withValues(alpha: 0.28)
                          : colors.dangerBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _result!.accepted
                                ? 'CERTIFICADO VALIDADO'
                                : 'CERTIFICADO REJEITADO',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _result!.accepted
                                  ? colors.secondaryText
                                  : colors.error,
                            ),
                          ),
                          Text(
                            'Risco antifraude: ${_result!.fraudRiskScore}/100',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.heading,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _result!.summary,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      if (_result!.forensicChecks.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        for (final chk in _result!.forensicChecks)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  chk.passed
                                      ? LucideIcons.checkCircle2
                                      : LucideIcons.alertTriangle,
                                  size: 14,
                                  color: chk.passed
                                      ? colors.secondaryText
                                      : colors.error,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    chk.detail,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
