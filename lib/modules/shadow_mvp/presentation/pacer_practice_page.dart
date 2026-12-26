import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../data/lesson_catalog.dart';
import '../data/practice_progress_store.dart';
import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';
import '../models/shadow_mvp_models.dart';
import '../pacer/pacer_controller.dart';
import '../pacer/pacer_models.dart';
import '../pacer/voice_recorder_service.dart';
import '../pacer/widgets/pacer_controls_bar.dart';
import '../pacer/widgets/pacer_review_sheet.dart';
import '../pacer/widgets/sentence_focus_view.dart';
import '../pacer/widgets/teleprompter_view.dart';
import '../pacer/widgets/wpm_selector_bar.dart';
import 'catalog_view.dart';
import 'pacer_coachmark_overlay.dart';
import 'reference_audio_controls.dart';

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
              ? 'Bài học này hiện không còn khả dụng.'
              : 'Không thể tải bài học này. Vui lòng thử lại.',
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
  final VoiceRecorderService _recorder = VoiceRecorderService();
  final GlobalKey _readerKey = GlobalKey();
  final GlobalKey _wpmBarKey = GlobalKey();
  final GlobalKey _controlsKey = GlobalKey();
  final GlobalKey _micKey = GlobalKey();
  PacerStatus _previousStatus = PacerStatus.idle;
  bool _reviewShown = false;
  bool _recordArmed = false;
  bool _isRecording = false;
  bool _isRecordPaused = false;
  bool _showCoachmark = false;
  String? _recordingError;

  @override
  void initState() {
    super.initState();
    _passage = widget.passage;
    _recordArmed = widget.record;
    bool initialShowTranslation = true;
    bool coachmarkSeen = true;
    try {
      initialShowTranslation = Storage.shadowMvpShowTranslation;
      coachmarkSeen = Storage.shadowMvpCoachmarkSeen;
    } catch (_) {}

    _controller = PacerController(
      passage: _passage,
      initialWpm: _passage.defaultWpm,
      initialMode: PacerMode.sentenceFocus,
      enableAudioRecording: widget.record,
      initialShowTranslation: initialShowTranslation,
      onTranslationToggled: (visible) {
        try {
          Storage.setShadowMvpShowTranslation(visible);
        } catch (_) {}
      },
    );

    _previousStatus = _controller.status;
    _controller.addListener(_handleStateChange);

    if (!coachmarkSeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _showCoachmark = true);
        }
      });
    }
  }

  void _dismissCoachmark() {
    setState(() => _showCoachmark = false);
    try {
      Storage.setShadowMvpCoachmarkSeen(true);
    } catch (_) {}
  }

  void _openCoachmark() {
    if (_controller.isRunning) {
      _controller.pause();
    }
    setState(() => _showCoachmark = true);
  }

  List<CoachmarkStep> get _coachmarkSteps => [
    CoachmarkStep(
      targetKey: _readerKey,
      title: 'Khung đọc trung tâm',
      description:
          'Vuốt lên/xuống hoặc chạm vào câu bất kỳ để chuyển nhanh. Biểu tượng dịch ở góc trên giúp ẩn/hiện nghĩa tiếng Việt.',
    ),
    CoachmarkStep(
      targetKey: _wpmBarKey,
      title: 'Chế độ đọc & Tốc độ',
      description:
          'Chuyển linh hoạt giữa Từng câu và Cuộn chữ. Tăng giảm WPM khi tự đọc hoặc chạm tốc độ 1.0x để chỉnh giọng mẫu (0.75x–1.15x).',
    ),
    CoachmarkStep(
      targetKey: _controlsKey,
      title: 'Nguồn phát & Điều khiển',
      description:
          'Dùng Nghe toàn bài để cảm nhịp, Nghe câu kèm nút Lặp cho câu khó, rồi chuyển Đọc theo WPM để tự chủ tốc độ nói.',
    ),
    CoachmarkStep(
      targetKey: _micKey,
      title: 'Thu âm đồng bộ theo bài',
      description:
          'Chạm Thu âm trước khi bấm Play — ứng dụng tự ghi giọng bạn theo đúng nhịp phát để nghe lại và so với giọng mẫu khi hoàn thành.',
    ),
  ];

  void _handleStateChange() {
    final prev = _previousStatus;
    final current = _controller.status;
    if (prev == current) return;
    _previousStatus = current;

    if (current == PacerStatus.completed && !_reviewShown && mounted) {
      _reviewShown = true;
      _completeAndShowReview();
      return;
    }

    if (!_recordArmed) return;

    if (current == PacerStatus.running) {
      _syncRecorderOnPlay();
    } else if (current == PacerStatus.paused) {
      _syncRecorderOnPause();
    } else if (current == PacerStatus.idle) {
      _syncRecorderOnReset();
    }
  }

  Future<void> _syncRecorderOnPlay() async {
    if (_recorder.isPaused) {
      await _recorder.resume();
      if (!mounted) return;
      setState(() {
        _isRecording = _recorder.isRecording;
        _isRecordPaused = _recorder.isPaused;
      });
      return;
    }
    if (_recorder.isRecording) return;

    final result = await _recorder.start(_passage.id);
    if (!mounted) return;
    setState(() {
      _isRecording = result.started;
      _isRecordPaused = false;
      _recordingError = result.error;
      if (!result.started) _recordArmed = false;
    });
  }

  Future<void> _syncRecorderOnPause() async {
    if (!_recorder.isRecording) return;
    await _recorder.pause();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _isRecordPaused = _recorder.isPaused;
    });
  }

  Future<void> _syncRecorderOnReset() async {
    if (!_recorder.hasActiveSession) return;
    await _recorder.cancel();
    if (!mounted) return;
    _controller.setRecordedAudioPath(null);
    setState(() {
      _isRecording = false;
      _isRecordPaused = false;
    });
  }

  Future<void> _toggleRecordArmed() async {
    if (_recordArmed) {
      String? savedPath;
      if (_recorder.hasActiveSession) {
        savedPath = await _recorder.stop();
      }
      if (!mounted) return;
      setState(() {
        _recordArmed = false;
        _isRecording = false;
        _isRecordPaused = false;
        _recordingError = null;
      });
      if (savedPath != null) {
        _controller.setRecordedAudioPath(savedPath);
      }
      return;
    }

    final perm = await _recorder.checkPermission();
    if (!mounted) return;
    if (!perm.granted) {
      setState(() {
        _recordArmed = false;
        _recordingError = perm.error;
      });
      return;
    }

    setState(() {
      _recordArmed = true;
      _recordingError = null;
    });

    // If playback is already running, begin recording right away
    if (_controller.isRunning) {
      await _syncRecorderOnPlay();
    }
  }

  Future<void> _completeAndShowReview() async {
    String? recordingPath = _controller.recordedAudioPath;
    if (_recorder.hasActiveSession) {
      final stopped = await _recorder.stop();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _isRecordPaused = false;
        });
      }
      if (stopped != null) {
        recordingPath = stopped;
        _controller.setRecordedAudioPath(stopped);
      }
    }

    final elapsedSeconds = (_controller.totalElapsedMs / 1000).round();
    final durationSeconds = elapsedSeconds > 0
        ? elapsedSeconds
        : (_passage.durationMs / 1000).round();

    try {
      await PracticeProgressStore.recordCompletion(
        passageId: _passage.id,
        durationSeconds: durationSeconds,
      );
      if (getIt.isRegistered<LessonCatalog>()) {
        getIt<LessonCatalog>().notifyProgressChanged();
      }
    } catch (_) {}

    if (!mounted) return;
    _showReviewSheet(recordingPath: recordingPath);
  }

  void _showReviewSheet({String? recordingPath}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => PacerReviewSheet(
        controller: _controller,
        recordedAudioPath: recordingPath,
        referenceAudioUrl: _passage.audioPath,
        onRetry: () {
          Navigator.of(sheetContext).pop();
          _reviewShown = false;
          _controller.setRecordedAudioPath(null);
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
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ShadowEditorialScaffold(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShadowSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: ShadowSpacing.sm),
                // Top Navigation Bar + Help + Synced Auto-Record Toggle
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: ShadowColors.ink,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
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
                    IconButton(
                      tooltip: 'Hướng dẫn',
                      icon: const Icon(
                        Icons.help_outline_rounded,
                        size: 20,
                        color: ShadowColors.muted,
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: _openCoachmark,
                    ),
                    const SizedBox(width: 2),
                    KeyedSubtree(
                      key: _micKey,
                      child: _MicTogglePill(
                        isArmed: _recordArmed,
                        isRecording: _isRecording,
                        isPaused: _isRecordPaused,
                        onTap: _toggleRecordArmed,
                      ),
                    ),
                  ],
                ),
                if (_recordingError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _recordingError!,
                    style: ShadowType.caption.copyWith(
                      fontSize: 11,
                      color: ShadowColors.warning,
                    ),
                  ),
                ],
                const SizedBox(height: ShadowSpacing.sm),

                // Main Reading View (Dual Mode) — maximized center area
                Expanded(
                  child: KeyedSubtree(
                    key: _readerKey,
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
                      KeyedSubtree(
                        key: _wpmBarKey,
                        child: WpmSelectorBar(controller: _controller),
                      ),
                      const SizedBox(height: ShadowSpacing.sm),
                      KeyedSubtree(
                        key: _controlsKey,
                        child: _passage.audioPath.startsWith('https://')
                            ? ReferenceAudioControls(
                                controller: _controller,
                                onFinish: _controller.finish,
                                wpmControls: PacerControlsBar(
                                  controller: _controller,
                                  onFinish: _controller.finish,
                                ),
                              )
                            : PacerControlsBar(
                                controller: _controller,
                                onFinish: _controller.finish,
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ShadowSpacing.sm),
              ],
            ),
          ),
        ),
        if (_showCoachmark)
          PacerCoachmarkOverlay(
            steps: _coachmarkSteps,
            onDismiss: _dismissCoachmark,
          ),
      ],
    );
  }
}

class _MicTogglePill extends StatelessWidget {
  const _MicTogglePill({
    required this.isArmed,
    required this.isRecording,
    required this.isPaused,
    required this.onTap,
  });

  final bool isArmed;
  final bool isRecording;
  final bool isPaused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isRecording
        ? const Color(0xFFB83A2D)
        : isArmed
        ? ShadowColors.ink
        : ShadowColors.paper;
    final borderColor = isRecording
        ? const Color(0xFFB83A2D)
        : isArmed
        ? ShadowColors.ink
        : ShadowColors.divider;
    final fgColor = (isRecording || isArmed)
        ? ShadowColors.paper
        : ShadowColors.ink;

    final label = isRecording
        ? 'ĐANG THU'
        : isPaused
        ? 'TẠM DỪNG'
        : isArmed
        ? 'CHỜ PHÁT'
        : 'THU ÂM';

    final tooltip = isArmed
        ? 'Tắt tự động thu khi phát'
        : 'Bật tự động thu âm đồng bộ khi phát';

    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: const BorderRadius.all(ShadowRadius.sm),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor),
            borderRadius: const BorderRadius.all(ShadowRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRecording
                    ? Icons.graphic_eq_rounded
                    : isArmed
                    ? Icons.mic_rounded
                    : Icons.mic_none_rounded,
                size: 15,
                color: fgColor,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: ShadowType.metadata.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.7,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
