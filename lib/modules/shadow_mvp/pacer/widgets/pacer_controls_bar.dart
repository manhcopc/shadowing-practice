import 'package:flutter/material.dart';
import '../../design/shadow_design_tokens.dart';
import '../pacer_controller.dart';

class PacerControlsBar extends StatelessWidget {
  const PacerControlsBar({
    super.key,
    required this.controller,
    required this.onFinish,
  });

  final PacerController controller;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isRunning = controller.isRunning;
        final isIdle = controller.isIdle;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Reset / Restart
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              iconSize: 20,
              color: ShadowColors.ink,
              disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
              tooltip: 'Bắt đầu lại',
              visualDensity: VisualDensity.compact,
              onPressed: (isIdle && controller.currentIndex == 0)
                  ? null
                  : controller.reset,
            ),

            // Previous sentence
            IconButton(
              icon: const Icon(Icons.skip_previous_rounded),
              iconSize: 24,
              color: ShadowColors.ink,
              disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
              tooltip: 'Câu trước',
              visualDensity: VisualDensity.compact,
              onPressed: controller.currentIndex > 0
                  ? controller.previousSentence
                  : null,
            ),

            // Compact Center Action Button (Start / Pause / Resume)
            GestureDetector(
              onTap: () {
                if (isIdle || controller.isCompleted) {
                  controller.start();
                } else {
                  controller.togglePlayPause();
                }
              },
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: ShadowColors.cta,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIdle || controller.isCompleted
                      ? Icons.play_arrow_rounded
                      : isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: ShadowColors.paper,
                  size: 26,
                ),
              ),
            ),

            // Next sentence
            IconButton(
              icon: const Icon(Icons.skip_next_rounded),
              iconSize: 24,
              color: ShadowColors.ink,
              disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
              tooltip: 'Câu tiếp theo',
              visualDensity: VisualDensity.compact,
              onPressed: controller.currentIndex < controller.totalSentences - 1
                  ? controller.nextSentence
                  : null,
            ),

            // Finish Button
            IconButton(
              icon: const Icon(Icons.check_circle_outline_rounded),
              iconSize: 22,
              color: (isRunning || controller.isPaused)
                  ? ShadowColors.success
                  : ShadowColors.muted.withValues(alpha: 0.4),
              disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
              tooltip: 'Hoàn thành',
              visualDensity: VisualDensity.compact,
              onPressed: (isRunning || controller.isPaused) ? onFinish : null,
            ),
          ],
        );
      },
    );
  }
}
