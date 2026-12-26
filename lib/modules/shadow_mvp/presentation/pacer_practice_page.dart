import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../data/lesson_catalog.dart';
import 'catalog_view.dart';
import 'reference_audio_controls.dart';
import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';
import '../models/shadow_mvp_models.dart';
import '../pacer/pacer_controller.dart';
import '../pacer/pacer_models.dart';
import '../pacer/widgets/pacer_controls_bar.dart';
import '../pacer/widgets/pacer_review_sheet.dart';
import '../pacer/widgets/sentence_focus_view.dart';
import '../pacer/widgets/teleprompter_view.dart';
import '../pacer/widgets/wpm_selector_bar.dart';

@RoutePage()
class PacerPracticePage extends StatefulWidget {
  const PacerPracticePage({
    super.key,
    required this.passageId,
    this.enableAudioRecording = false,
  });

  final String passageId;
  final bool enableAudioRecording;

  @override
  State<PacerPracticePage> createState() => _PacerPracticePageState();
}

class _PacerPracticePageState extends State<PacerPracticePage> {
  late Future<ShadowPassage> _detail = _load();
  Future<ShadowPassage> _load() =>
      getIt<LessonCatalog>().detail(widget.passageId);
  @override
  void didUpdateWidget(covariant PacerPracticePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.passageId != widget.passageId) _detail = _load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ShadowPassage>(
    future: _detail,
    builder: (_, state) {
      if (state.connectionState != ConnectionState.done) {
        return const LessonStatus();
      }
      if (state.hasError) {
        final error = state.error;
        final missing =
            error is DioException && error.response?.statusCode == 404;
        return LessonStatus(
          message: missing
              ? 'This lesson is no longer available.'
              : 'Could not load this lesson.',
          retry: () {
            getIt<LessonCatalog>().retry();
            setState(() => _detail = _load());
          },
        );
      }
      return _Practice(
        key: ValueKey(widget.passageId),
        passage: state.requireData,
        record: widget.enableAudioRecording,
      );
    },
  );
}

class _Practice extends StatefulWidget {
  const _Practice({super.key, required this.passage, required this.record});
  final ShadowPassage passage;
  final bool record;
  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  late final PacerController _controller;
  late final ShadowPassage _passage;
  PacerStatus _previousStatus = PacerStatus.idle;
  bool _reviewShown = false;

  @override
  void initState() {
    super.initState();
    _passage = widget.passage;
    _controller = PacerController(
      passage: _passage,
      initialWpm: _passage.defaultWpm,
      initialMode: PacerMode.sentenceFocus,
      enableAudioRecording: widget.record,
    );

    _previousStatus = _controller.status;
    _controller.addListener(_handleStateChange);
  }

  void _handleStateChange() {
    final currentStatus = _controller.status;
    final transitionedToCompleted =
        _previousStatus != PacerStatus.completed &&
        currentStatus == PacerStatus.completed;
    _previousStatus = currentStatus;

    if (transitionedToCompleted && !_reviewShown && mounted) {
      _reviewShown = true;
      _showReviewSheet();
    }
  }

  void _showReviewSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => PacerReviewSheet(
        controller: _controller,
        onRetry: () {
          Navigator.of(sheetContext).pop();
          _reviewShown = false;
          _controller.start();
        },
      ),
    ).then((_) {
      _reviewShown = false;
      if (mounted && _controller.isCompleted) {
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_handleStateChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadowEditorialScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShadowSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: ShadowSpacing.sm),
            // Top Navigation Bar
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: ShadowColors.ink,
                  ),
                  onPressed: () => context.router.maybePop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: ShadowSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _passage.title,
                        style: ShadowType.title.copyWith(fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${_passage.level.code} · ${_passage.topic.label}',
                        style: ShadowType.metadata.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                ShadowPill(label: _passage.level.code, selected: true),
              ],
            ),
            const SizedBox(height: ShadowSpacing.sm),

            // Main Reading View (Dual Mode) — maximized center area
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  switch (_controller.mode) {
                    case PacerMode.sentenceFocus:
                      return SentenceFocusView(controller: _controller);
                    case PacerMode.teleprompter:
                      return TeleprompterView(controller: _controller);
                  }
                },
              ),
            ),
            const SizedBox(height: ShadowSpacing.sm),

            // Unified Compact Editorial Bottom Control Dock
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: ShadowColors.paper,
                borderRadius: const BorderRadius.all(ShadowRadius.lg),
                border: Border.all(color: ShadowColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WpmSelectorBar(controller: _controller),
                  const SizedBox(height: ShadowSpacing.sm),
                  if (_passage.audioPath.startsWith('https://'))
                    ReferenceAudioControls(
                      controller: _controller,
                      wpmControls: PacerControlsBar(
                        controller: _controller,
                        onFinish: _controller.finish,
                      ),
                    )
                  else
                    PacerControlsBar(
                      controller: _controller,
                      onFinish: _controller.finish,
                    ),
                ],
              ),
            ),
            const SizedBox(height: ShadowSpacing.sm),
          ],
        ),
      ),
    );
  }
}
