import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/job.dart';
import '../../theme/app_theme.dart';
import '../../widgets/opportunity_tile.dart';
import '../../widgets/status_view.dart';

class MatchesTab extends StatelessWidget {
  final List<MatchItem> matches;
  final void Function(MatchItem match) onSelectMatch;
  final Future<void> Function(MatchItem match)? onDeleteMatch;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onExplore;
  final String? errorMessage;

  const MatchesTab({
    super.key,
    required this.matches,
    required this.onSelectMatch,
    this.onDeleteMatch,
    this.onRefresh,
    this.onExplore,
    this.errorMessage,
  });

  Future<void> _confirmDelete(BuildContext context, MatchItem match) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conversa encerrada?'),
        content: Text(
          'A conversa com ${match.company} na vaga "${match.title}" será removida permanentemente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.colors.error,
              foregroundColor: ctx.colors.isDark ? AppColors.ink : Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onDeleteMatch?.call(match);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Seus matches',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: colors.heading,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Atualizar matches',
                  onPressed: onRefresh,
                  icon: const Icon(LucideIcons.refreshCw, size: 20),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'O interesse foi mútuo. A empresa envia a primeira mensagem.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '$errorMessage Seus dados anteriores foram mantidos.',
                style: TextStyle(color: colors.error),
              ),
            ),
        const SizedBox(height: 16),
        Expanded(
          child: matches.isEmpty
              ? StatusView(
                  title: 'As próximas conversas começam aqui',
                  message: 'Quando você e uma empresa demonstrarem interesse, o match aparecerá aqui. A empresa envia a primeira mensagem.',
                  actionLabel: onExplore != null
                      ? 'Explorar vagas'
                      : 'Atualizar matches',
                  onAction:
                      onExplore ??
                      () {
                        onRefresh?.call();
                      },
                  icon: LucideIcons.messageCircle,
                )
              : RefreshIndicator(
                  onRefresh: onRefresh ?? () async {},
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      return OpportunityTile(
                        title: match.title,
                        company: match.company,
                        logo: match.logo,
                        detail: match.isClosed
                            ? '${match.closedReasonLabel} · Abrir histórico'
                            : 'Abrir conversa',
                        supporting: match.date,
                        icon: LucideIcons.messageCircle,
                        trailing: match.isClosed && onDeleteMatch != null
                            ? IconButton(
                                tooltip: 'Excluir conversa encerrada',
                                icon: Icon(
                                  LucideIcons.trash2,
                                  size: 18,
                                  color: colors.error,
                                ),
                                onPressed: () => _confirmDelete(context, match),
                              )
                            : null,
                        onTap: () => onSelectMatch(match),
                      );
                    },
                  ),
                ),
        ),
        ],
      ),
    );
  }
}
