import 'package:flutter/material.dart';
import '../../design/shadow_design_tokens.dart';
import '../pacer_calculator.dart';
import '../pacer_controller.dart';
import '../pacer_models.dart';

class WpmSelectorBar extends StatelessWidget {
  const WpmSelectorBar({super.key, required this.controller});

  final PacerController controller;

  static const int _wpmStep = 10;
  static const List<double> _audioSpeedSteps = [0.75, 0.9, 1.0, 1.15];

  void _cycleAudioSpeed() {
    final current = controller.audioSpeed;
    final idx = _audioSpeedSteps.indexWhere((s) => (s - current).abs() < 0.02);
    final next = _audioSpeedSteps[(idx + 1) % _audioSpeedSteps.length];
    controller.setAudioSpeed(next);
  }

  String _formatSpeed(double speed) {
    final formatted = speed == speed.roundToDouble()
        ? speed.toStringAsFixed(1)
        : speed.toString().replaceAll(RegExp(r'0+$'), '');
    return '${formatted}x';
  }

  void _stepWpm(int delta) {
    final next = (controller.wpm + delta).clamp(
      PacerCalculator.minWpm,
      PacerCalculator.maxWpm,
    );
    controller.setWpm(next);
  }

  void _openSpeedSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ShadowColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: ShadowRadius.lg),
      ),
      builder: (_) => _SpeedPickerSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final canDecrease = controller.wpm > PacerCalculator.minWpm;
        final canIncrease = controller.wpm < PacerCalculator.maxWpm;

        return Row(
          children: [
            // Compact segmented toggle: Từng câu | Cuộn chữ
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: ShadowColors.faint,
                border: Border.all(color: ShadowColors.divider),
                borderRadius: const BorderRadius.all(ShadowRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeSegment(
                    label: 'TỪNG CÂU',
                    selected: controller.mode == PacerMode.sentenceFocus,
                    onTap: () => controller.setMode(PacerMode.sentenceFocus),
                  ),
                  _ModeSegment(
                    label: 'CUỘN CHỮ',
                    selected: controller.mode == PacerMode.teleprompter,
                    onTap: () => controller.setMode(PacerMode.teleprompter),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Compact WPM +/- stepper or interactive audio speed pill
            if (controller.followingAudio)
              Tooltip(
                message: 'Tốc độ audio',
                child: InkWell(
                  borderRadius: const BorderRadius.all(ShadowRadius.sm),
                  onTap: _cycleAudioSpeed,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ShadowColors.faint,
                      border: Border.all(color: ShadowColors.divider),
                      borderRadius: const BorderRadius.all(ShadowRadius.sm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.speed_rounded,
                          size: 14,
                          color: ShadowColors.ink,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatSpeed(controller.audioSpeed),
                          style: ShadowType.title.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                decoration: BoxDecoration(
                  color: ShadowColors.faint,
                  border: Border.all(color: ShadowColors.divider),
                  borderRadius: const BorderRadius.all(ShadowRadius.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperIconButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Giảm tốc độ',
                      onTap: canDecrease ? () => _stepWpm(-_wpmStep) : null,
                    ),
                    InkWell(
                      borderRadius: const BorderRadius.all(ShadowRadius.sm),
                      onTap: () => _openSpeedSheet(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${controller.wpm}',
                              style: ShadowType.title.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'WPM',
                              style: ShadowType.metadata.copyWith(
                                fontSize: 9,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _StepperIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Tăng tốc độ',
                      onTap: canIncrease ? () => _stepWpm(_wpmStep) : null,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? ShadowColors.ink : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: Text(
          label,
          style: ShadowType.metadata.copyWith(
            fontSize: 10,
            color: selected ? ShadowColors.paper : ShadowColors.graphite,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  const _StepperIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(6)),
        onTap: onTap,
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(
            icon,
            size: 16,
            color: onTap == null
                ? ShadowColors.muted.withValues(alpha: 0.4)
                : ShadowColors.ink,
          ),
        ),
      ),
    );
  }
}

class _SpeedPickerSheet extends StatelessWidget {
  const _SpeedPickerSheet({required this.controller});

  final PacerController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final estimatedTime = PacerCalculator.formatDurationMs(
            controller.timingPlan.totalDurationMs,
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              ShadowSpacing.lg,
              ShadowSpacing.md,
              ShadowSpacing.lg,
              ShadowSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TỐC ĐỘ ĐỌC · ${controller.wpm} WPM',
                      style: ShadowType.metadata.copyWith(
                        color: ShadowColors.ink,
                      ),
                    ),
                    Text(
                      'Ước tính: $estimatedTime',
                      style: ShadowType.caption,
                    ),
                  ],
                ),
                const SizedBox(height: ShadowSpacing.sm),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: ShadowColors.ink,
                    inactiveTrackColor: ShadowColors.divider,
                    thumbColor: ShadowColors.ink,
                    overlayColor: ShadowColors.ink.withValues(alpha: 0.1),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                  ),
                  child: Slider(
                    value: controller.wpm.toDouble(),
                    min: PacerCalculator.minWpm.toDouble(),
                    max: PacerCalculator.maxWpm.toDouble(),
                    divisions: 36,
                    onChanged: (val) => controller.setWpm(val.round()),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PresetChip(
                      label: 'Chậm (90)',
                      isSelected: controller.wpm == 90,
                      onTap: () => controller.setWpm(90),
                    ),
                    const SizedBox(width: ShadowSpacing.sm),
                    _PresetChip(
                      label: 'Vừa (120)',
                      isSelected: controller.wpm == 120,
                      onTap: () => controller.setWpm(120),
                    ),
                    const SizedBox(width: ShadowSpacing.sm),
                    _PresetChip(
                      label: 'Nhanh (150)',
                      isSelected: controller.wpm == 150,
                      onTap: () => controller.setWpm(150),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: const BorderRadius.all(ShadowRadius.sm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? ShadowColors.ink : Colors.transparent,
          border: Border.all(
            color: isSelected ? ShadowColors.ink : ShadowColors.divider,
          ),
          borderRadius: const BorderRadius.all(ShadowRadius.sm),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? ShadowColors.paper : ShadowColors.muted,
          ),
        ),
      ),
    );
  }
}
