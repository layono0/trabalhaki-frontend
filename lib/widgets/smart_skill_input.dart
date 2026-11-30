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

class SmartSkillInput extends StatefulWidget {
  final List<String> selectedSkills;
  final ValueChanged<String> onAddSkill;
  final ValueChanged<String> onRemoveSkill;
  final Future<List<SkillSuggestion>> Function(String query) searchSkills;
  final String hintText;

  const SmartSkillInput({
    super.key,
    required this.selectedSkills,
    required this.onAddSkill,
    required this.onRemoveSkill,
    required this.searchSkills,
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
  }

  @override
  void dispose() {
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
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final results = await widget.searchSkills(query.trim());
        if (!mounted || seq != _searchSeq) return;
        final filtered = results
            .where(
              (item) => !widget.selectedSkills.any(
                (sel) =>
                    sel.trim().toLowerCase() ==
                    item.canonicalName.trim().toLowerCase(),
              ),
            )
            .toList();
        setState(() => _suggestions = filtered);
      } catch (_) {
        if (mounted && seq == _searchSeq) {
          setState(() => _suggestions = const []);
        }
      }
    });
  }

  void _commitSkill([String? value]) {
    final clean = (value ?? _controller.text).trim();
    if (clean.isEmpty || containsProfanity(clean)) return;
    if (!widget.selectedSkills.any(
      (s) => s.trim().toLowerCase() == clean.toLowerCase(),
    )) {
      widget.onAddSkill(clean);
    }
    _controller.clear();
    setState(() {
      _suggestions = const [];
      _showSuggestions = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _controller.text.trim();
    final hasProfanity = containsProfanity(_controller.text);
    final hasExactMatch = _suggestions.any(
      (s) =>
          s.canonicalName.toLowerCase() == trimmed.toLowerCase() ||
          (s.matchedAlias != null &&
              s.matchedAlias!.toLowerCase() == trimmed.toLowerCase()),
    );
    final showCreateRow = trimmed.isNotEmpty && !hasExactMatch && !hasProfanity;

    return Column(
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
                  errorText:
                      hasProfanity ? profanityErrorMessage('competência') : null,
                ),
                onChanged: (val) {
                  setState(() => _showSuggestions = true);
                  _scheduleSearch(val);
                },
                onSubmitted: _commitSkill,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Adicionar competência',
              icon: const Icon(LucideIcons.plus, size: 20),
              onPressed: _commitSkill,
            ),
          ],
        ),
        if (_showSuggestions && (_suggestions.isNotEmpty || showCreateRow))
          Container(
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: AppColors.border),
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              children: [
                for (final item in _suggestions)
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
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                if (item.matchedAlias != null &&
                                    item.matchedAlias!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.matchedAlias} → vinculado a ${item.canonicalName}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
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
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              _categoryLabels[item.category] ?? 'Geral',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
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
                        border: _suggestions.isNotEmpty
                            ? const Border(
                                top: BorderSide(color: AppColors.border),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.plus,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Criar competência "$trimmed"',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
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
      ],
    );
  }
}
