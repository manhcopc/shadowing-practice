import 'package:flutter/material.dart';

import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';

class CoachmarkStep {
  const CoachmarkStep({
    required this.targetKey,
    required this.title,
    required this.description,
  });

  final GlobalKey targetKey;
  final String title;
  final String description;
}

class PacerCoachmarkOverlay extends StatefulWidget {
  const PacerCoachmarkOverlay({
    super.key,
    required this.steps,
    required this.onDismiss,
  });

  final List<CoachmarkStep> steps;
  final VoidCallback onDismiss;

  @override
  State<PacerCoachmarkOverlay> createState() => _PacerCoachmarkOverlayState();
}

class _PacerCoachmarkOverlayState extends State<PacerCoachmarkOverlay> {
  int _index = 0;

  Rect? _measureTarget(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final offset = renderObject.localToGlobal(Offset.zero);
    return (offset & renderObject.size).inflate(5);
  }

  void _next() {
    if (_index < widget.steps.length - 1) {
      setState(() => _index++);
    } else {
      widget.onDismiss();
    }
  }

  void _back() {
    if (_index > 0) {
      setState(() => _index--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];
    final screen = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final targetRect = _measureTarget(step.targetKey);
    final isLast = _index == widget.steps.length - 1;

    // Place tooltip card below target if target is in upper half, else above.
    final placeBelow =
        targetRect == null || targetRect.center.dy < screen.height * 0.48;

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // Spotlight scrim with cutout around target widget
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _next,
              child: CustomPaint(
                size: screen,
                painter: _SpotlightBackdropPainter(targetRect: targetRect),
              ),
            ),

            // Editorial Tooltip Card
            Positioned(
              left: ShadowSpacing.lg,
              right: ShadowSpacing.lg,
              top: placeBelow
                  ? (targetRect != null
                            ? targetRect.bottom + 14
                            : screen.height * 0.35)
                        .clamp(padding.top + 16, screen.height - 260)
                  : null,
              bottom: !placeBelow
                  ? (screen.height - targetRect.top + 14).clamp(
                      padding.bottom + 16,
                      screen.height - 260,
                    )
                  : null,
              child: Container(
                padding: const EdgeInsets.all(ShadowSpacing.lg),
                decoration: BoxDecoration(
                  color: ShadowColors.paper,
                  borderRadius: const BorderRadius.all(ShadowRadius.lg),
                  border: Border.all(color: ShadowColors.divider),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ShadowMetadataLabel(
                          'Hướng dẫn · ${_index + 1}/${widget.steps.length}',
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: widget.onDismiss,
                          style: TextButton.styleFrom(
                            foregroundColor: ShadowColors.muted,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'BỎ QUA',
                            style: ShadowType.metadata.copyWith(
                              color: ShadowColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ShadowSpacing.xs),
                    Text(
                      step.title,
                      style: ShadowType.title.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: ShadowSpacing.xs),
                    Text(step.description, style: ShadowType.body),
                    const SizedBox(height: ShadowSpacing.md),
                    Row(
                      children: [
                        if (_index > 0) ...[
                          TextButton(
                            onPressed: _back,
                            style: TextButton.styleFrom(
                              foregroundColor: ShadowColors.ink,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ShadowSpacing.sm,
                              ),
                            ),
                            child: Text(
                              'TRƯỚC',
                              style: ShadowType.metadata.copyWith(
                                color: ShadowColors.ink,
                              ),
                            ),
                          ),
                          const Spacer(),
                        ] else
                          const Spacer(),
                        FilledButton(
                          onPressed: _next,
                          style: FilledButton.styleFrom(
                            backgroundColor: ShadowColors.cta,
                            foregroundColor: ShadowColors.paper,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ShadowSpacing.lg,
                              vertical: 10,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(ShadowRadius.sm),
                            ),
                          ),
                          child: Text(
                            isLast ? 'BẮT ĐẦU LUYỆN' : 'TIẾP THEO',
                            style: ShadowType.metadata.copyWith(
                              color: ShadowColors.paper,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightBackdropPainter extends CustomPainter {
  const _SpotlightBackdropPainter({required this.targetRect});

  final Rect? targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    final fullScreen = Path()..addRect(Offset.zero & size);
    final scrimPaint = Paint()..color = Colors.black.withValues(alpha: 0.62);

    if (targetRect == null) {
      canvas.drawPath(fullScreen, scrimPaint);
      return;
    }

    final cutoutRRect = RRect.fromRectAndRadius(
      targetRect!,
      const Radius.circular(14),
    );
    final cutoutPath = Path()..addRRect(cutoutRRect);
    final maskedPath = Path.combine(
      PathOperation.difference,
      fullScreen,
      cutoutPath,
    );
    canvas.drawPath(maskedPath, scrimPaint);

    // Subtle Editorial ivory outline around the highlighted target
    final borderPaint = Paint()
      ..color = ShadowColors.ivory.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(cutoutRRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightBackdropPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}
