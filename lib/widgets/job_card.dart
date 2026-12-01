import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/job.dart';
import '../theme/app_theme.dart';
import 'cached_avatar_image.dart';

enum SwipeDirection { left, right }

/// Controller to trigger programmatic swipes on the front JobCard.
class JobCardController {
  JobCardState? _state;

  void _attach(JobCardState state) {
    _state = state;
  }

  void _detach(JobCardState state) {
    if (_state == state) {
      _state = null;
    }
  }

  bool get hasAttachedCard => _state != null;

  void swipe(SwipeDirection direction) {
    _state?.swipeCard(direction);
  }
}

class JobCard extends StatefulWidget {
  final Job job;
  final bool isFront;
  final int stackIndex;
  final JobCardController? controller;
  final void Function(Job job, SwipeDirection direction)? onSwipe;
  final VoidCallback? onClick;

  const JobCard({
    required this.job,
    required this.isFront,
    this.stackIndex = 0,
    this.controller,
    this.onSwipe,
    this.onClick,
    super.key,
  });

  @override
  State<JobCard> createState() => JobCardState();
}

class JobCardState extends State<JobCard> with SingleTickerProviderStateMixin {
  Offset _dragOffset = Offset.zero;
  late AnimationController _animController;
  Animation<Offset>? _offsetAnimation;
  bool _isSwipingOut = false;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        )..addListener(() {
          if (_offsetAnimation != null) {
            setState(() {
              _dragOffset = _offsetAnimation!.value;
            });
          }
        });

    if (widget.isFront) {
      widget.controller?._attach(this);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animController.duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
  }

  @override
  void didUpdateWidget(covariant JobCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.isFront != widget.isFront) {
      oldWidget.controller?._detach(this);
      if (widget.isFront) {
        widget.controller?._attach(this);
      }
    }

    if (oldWidget.job.id != widget.job.id) {
      _animController.stop();
      _isSwipingOut = false;
      _dragOffset = Offset.zero;
      _offsetAnimation = null;
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _animController.dispose();
    super.dispose();
  }

  void swipeCard(SwipeDirection direction) {
    if (_isSwipingOut) return;
    _isSwipingOut = true;
    final screenWidth = MediaQuery.maybeOf(context)?.size.width ?? 500.0;
    final targetX = direction == SwipeDirection.right
        ? screenWidth * 1.5
        : -screenWidth * 1.5;

    _offsetAnimation =
        Tween<Offset>(
          begin: _dragOffset,
          end: Offset(targetX, _dragOffset.dy * 1.2),
        ).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward(from: 0).then((_) {
      if (mounted) {
        widget.onSwipe?.call(widget.job, direction);
      }
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!widget.isFront || _isSwipingOut) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!widget.isFront || _isSwipingOut) return;

    if (_dragOffset.dx > 100) {
      swipeCard(SwipeDirection.right);
    } else if (_dragOffset.dx < -100) {
      swipeCard(SwipeDirection.left);
    } else {
      _offsetAnimation = Tween<Offset>(begin: _dragOffset, end: Offset.zero)
          .animate(
            CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
          );
      _animController.forward(from: 0).then((_) {
        if (mounted) {
          setState(() {
            _dragOffset = Offset.zero;
            _offsetAnimation = null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (!widget.isFront) {
      final double yOffset = widget.stackIndex == 1 ? 10.0 : 20.0;
      final double scale = widget.stackIndex == 1 ? 0.96 : 0.92;
      final double opacity = widget.stackIndex == 1 ? 0.88 : 0.72;

      return Transform.translate(
        offset: Offset(0, yOffset),
        child: Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: _buildCardContent(colors, isFrontCard: false),
          ),
        ),
      );
    }

    final rotationAngle =
        (_dragOffset.dx / 220).clamp(-1.0, 1.0) * (13 * math.pi / 180);
    final likeOpacity = (_dragOffset.dx / 100).clamp(0.0, 1.0);
    final passOpacity = (-_dragOffset.dx / 100).clamp(0.0, 1.0);

    return GestureDetector(
      onHorizontalDragUpdate: _onPanUpdate,
      onHorizontalDragEnd: _onPanEnd,
      onHorizontalDragCancel: () {
        if (!_isSwipingOut) _onPanEnd(DragEndDetails());
      },
      onTap: widget.onClick,
      child: Transform.translate(
        offset: _dragOffset,
        child: Transform.rotate(
          angle: rotationAngle,
          alignment: Alignment.bottomCenter,
          child: Stack(
            children: [
              _buildCardContent(colors, isFrontCard: true),
              // LIKE STAMP ("INTERESSADO") — high contrast + protective fill
              if (likeOpacity > 0)
                Positioned(
                  top: 28,
                  left: 24,
                  child: Opacity(
                    opacity: likeOpacity,
                    child: Transform.rotate(
                      angle: -10 * math.pi / 180,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondarySoft.withValues(alpha: 0.96),
                          border: Border.all(
                            color: colors.secondaryText,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Text(
                          'INTERESSADO',
                          style: TextStyle(
                            color: colors.secondaryText,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // PASS STAMP ("PASSAR") — high contrast + protective fill
              if (passOpacity > 0)
                Positioned(
                  top: 28,
                  right: 24,
                  child: Opacity(
                    opacity: passOpacity,
                    child: Transform.rotate(
                      angle: 10 * math.pi / 180,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colors.dangerBg.withValues(alpha: 0.96),
                          border: Border.all(
                            color: colors.error,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Text(
                          'PASSAR',
                          style: TextStyle(
                            color: colors.error,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardContent(AppPalette colors, {required bool isFrontCard}) {
    final job = widget.job;
    return ExcludeSemantics(
      excluding: !isFrontCard,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(
            color: isFrontCard ? colors.borderStrong : colors.border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: colors.isDark
                    ? (isFrontCard ? 0.45 : 0.25)
                    : (isFrontCard ? 0.10 : 0.05),
              ),
              blurRadius: isFrontCard ? 22 : 12,
              offset: Offset(0, isFrontCard ? 10 : 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: colors.surface,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            child: Container(
                              width: 48,
                              height: 48,
                              color: colors.surfaceMuted,
                              child: CachedAvatarImage(
                                url: job.logo,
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
                                  job.company,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: colors.heading,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  job.postedAt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (job.compatibilityScore != null)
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
                                  const SizedBox(width: 4),
                                  Text(
                                    '${job.compatibilityScore}%',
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
                      const SizedBox(height: 18),
                      Text(
                        job.title,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: colors.heading,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        job.salary,
                        style: TextStyle(
                          fontSize: 19,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          color: colors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildTag(colors, LucideIcons.mapPin, job.location),
                          _buildTag(colors, LucideIcons.building, job.type),
                          _buildTag(colors, LucideIcons.briefcase, job.contract),
                          if (job.level.isNotEmpty)
                            _buildTag(colors, LucideIcons.layers, job.level),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Sobre a oportunidade',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: colors.heading,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        job.description.isEmpty
                            ? 'Abra os detalhes para saber mais sobre esta vaga.'
                            : job.description,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isFrontCard)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.border)),
                  ),
                  child: TextButton.icon(
                    onPressed: widget.onClick,
                    icon: const Icon(LucideIcons.arrowUpRight, size: 17),
                    label: const Text('Ver detalhes da vaga'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(AppPalette colors, IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: colors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      border: Border.all(color: colors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.textSecondary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
