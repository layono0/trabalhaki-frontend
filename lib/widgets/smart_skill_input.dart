import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/skill_suggestion.dart';
import '../theme/app_theme.dart';
import '../utils/profanity_filter.dart';

const Map<String, String> _categoryLabels = {
  'TECH': 'Tecnologia',
  'DATA': 'Dados',
  'DESIGN': 'Design',
  'ADMIN': 'Administrativo',
  'MANAGEMENT': 'Gestão',
  'SALES': 'Vendas',
  'SERVICE': 'Serviços',
  'CUSTOMER_SERVICE': 'Atendimento',
  'SOFT_SKILLS': 'Comportamental',
  'GENERAL': 'Geral',
};

/// Allows parent forms (like profile editing) to inspect and commit any
/// pending typed skill before saving so typed skills are never silently lost.
class SmartSkillInputController {
  List<String> Function()? _commitPending;
  String Function()? _getPendingText;
  VoidCallback? _clear;

  void _attach({
    required List<String> Function() commitPending,
    required String Function() getPendingText,
    required VoidCallback clear,
  }) {
    _commitPending = commitPending;
    _getPendingText = getPendingText;
    _clear = clear;
  }

  void _detach() {
    _commitPending = null;
    _getPendingText = null;
    _clear = null;
  }

  String get pendingText => _getPendingText?.call() ?? '';

  List<String> commitPending() => _commitPending?.call() ?? const [];

  void clear() => _clear?.call();
}

class SmartSkillInput extends StatefulWidget {
  final List<String> selectedSkills;
  final ValueChanged<String> onAddSkill;
  final ValueChanged<String> onRemoveSkill;
  final Future<List<SkillSuggestion>> Function(String query) searchSkills;
  final SmartSkillInputController? controller;
  final List<String> quickSuggestions;
  final String hintText;

  const SmartSkillInput({
    super.key,
    required this.selectedSkills,
    required this.onAddSkill,
    required this.onRemoveSkill,
    required this.searchSkills,
    this.controller,
    this.quickSuggestions = const [],
    this.hintText = 'Adicionar competência (ex: Flutter, JS, SAC)',
  });

  @override
  State<SmartSkillInput> createState() => _SmartSkillInputState();
}

class _SmartSkillInputState extends State<SmartSkillInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  List<SkillSuggestion> _suggestions = const [];
  bool _showSuggestions = false;
  int _searchSeq = 0;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    widget.controller?._attach(
      commitPending: () => _commitRawInput(_controller.text, preferCanonical: true),
      getPendingText: () => _controller.text,
      clear: () {
        _controller.clear();
        if (mounted) {
          setState(() {
            _suggestions = const [];
            _showSuggestions = false;
          });
        }
      },
    );
  }

  @override
  void didUpdateWidget(covariant SmartSkillInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      widget.controller?._attach(
        commitPending: () => _commitRawInput(_controller.text, preferCanonical: true),
        getPendingText: () => _controller.text,
        clear: () {
          _controller.clear();
          if (mounted) {
            setState(() {
              _suggestions = const [];
              _showSuggestions = false;
            });
          }
        },
      );
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _debounce?.cancel();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      setState(() => _showSuggestions = true);
      _scheduleSearch(_controller.text);
    }
  }

  void _scheduleSearch(String query) {
    _debounce?.cancel();
    final seq = ++_searchSeq;
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      try {
        final results = await widget.searchSkills(query.trim());
        if (!mounted || seq != _searchSeq) return;
        setState(() => _suggestions = results);
      } catch (_) {
        if (mounted && seq == _searchSeq) {
          setState(() => _suggestions = const []);
        }
      }
    });
  }

  String _resolveToken(String token) {
    final lower = token.toLowerCase();
    for (final item in _suggestions) {
      if (item.canonicalName.toLowerCase() == lower ||
          (item.matchedAlias != null &&
              item.matchedAlias!.toLowerCase() == lower)) {
        return item.canonicalName;
      }
    }
    return token;
  }

  List<String> _commitRawInput(String raw, {required bool preferCanonical}) {
    final parts = raw
        .split(RegExp(r'[,;]+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return const [];

    final added = <String>[];
    var blocked = false;
    final seenLower = widget.selectedSkills
        .map((s) => s.trim().toLowerCase())
        .toSet();

    for (final part in parts) {
      if (containsProfanity(part)) {
        blocked = true;
        continue;
      }
      final resolved = preferCanonical ? _resolveToken(part) : part;
      final key = resolved.trim().toLowerCase();
      if (!seenLower.contains(key)) {
        seenLower.add(key);
        widget.onAddSkill(resolved);
        added.add(resolved);
      }
    }

    if (!blocked) {
      _controller.clear();
      if (mounted) {
        setState(() {
          _suggestions = const [];
          _showSuggestions = false;
        });
      }
    }
    return added;
  }

  void _commitSkill([String? value]) {
    if (value != null) {
      _commitRawInput(value, preferCanonical: false);
    } else {
      _commitRawInput(_controller.text, preferCanonical: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _controller.text.trim();
    final hasProfanity = containsProfanity(_controller.text);
    final selectedLower = widget.selectedSkills
        .map((s) => s.trim().toLowerCase())
        .toSet();
    final visibleSuggestions = _suggestions
        .where((item) => !selectedLower.contains(item.canonicalName.trim().toLowerCase()))
        .toList();

    final hasExactMatch = visibleSuggestions.any(
      (s) =>
          s.canonicalName.toLowerCase() == trimmed.toLowerCase() ||
          (s.matchedAlias != null &&
              s.matchedAlias!.toLowerCase() == trimmed.toLowerCase()),
    );
    final showCreateRow = trimmed.isNotEmpty && !hasExactMatch && !hasProfanity;
    final availableQuick = widget.quickSuggestions
        .where((s) => !selectedLower.contains(s.trim().toLowerCase()))
        .take(8)
        .toList();

    return TapRegion(
      onTapOutside: (_) {
        if (_showSuggestions) {
          setState(() => _showSuggestions = false);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.selectedSkills.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.selectedSkills
                  .map(
                    (skill) => Chip(
                      label: Text(skill, style: const TextStyle(fontSize: 13)),
                      deleteIcon: const Icon(LucideIcons.x, size: 14),
                      onDeleted: () => widget.onRemoveSkill(skill),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    errorText: hasProfanity
                        ? profanityErrorMessage('competência')
                        : null,
                  ),
                  onChanged: (val) {
                    setState(() => _showSuggestions = true);
                    _scheduleSearch(val);
                  },
                  onSubmitted: (val) => _commitRawInput(val, preferCanonical: true),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Adicionar competência',
                icon: const Icon(LucideIcons.plus, size: 20),
                onPressed: hasProfanity ? null : _commitSkill,
              ),
            ],
          ),
          if (_showSuggestions && (visibleSuggestions.isNotEmpty || showCreateRow))
            Container(
              margin: const EdgeInsets.only(top: 6),
              constraints: const BoxConstraints(maxHeight: 220),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: context.colors.border),
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: [
                  for (final item in visibleSuggestions)
                    InkWell(
                      onTap: () => _commitSkill(item.canonicalName),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.canonicalName,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: context.colors.heading,
                                    ),
                                  ),
                                  if (item.matchedAlias != null &&
                                      item.matchedAlias!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.matchedAlias} → vinculado a ${item.canonicalName}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: context.colors.isDark
                                            ? context.colors.accent
                                            : context.colors.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.surfaceMuted,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: context.colors.border),
                              ),
                              child: Text(
                                _categoryLabels[item.category] ?? 'Geral',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (showCreateRow)
                    InkWell(
                      onTap: () => _commitSkill(trimmed),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          border: visibleSuggestions.isNotEmpty
                              ? Border(
                                  top: BorderSide(color: context.colors.border),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.plus,
                              size: 15,
                              color: context.colors.isDark
                                  ? context.colors.accent
                                  : context.colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Criar competência "$trimmed"',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: context.colors.isDark
                                      ? context.colors.accent
                                      : context.colors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (availableQuick.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: availableQuick
                  .map(
                    (skill) => ActionChip(
                      avatar: Icon(
                        LucideIcons.plus,
                        size: 14,
                        color: context.colors.isDark
                            ? context.colors.accent
                            : context.colors.primary,
                      ),
                      label: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _commitSkill(skill),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
