import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../design/shadow_design_tokens.dart';
import '../../design/shadow_editorial_widgets.dart';
import '../pacer_calculator.dart';
import '../pacer_controller.dart';

class PacerReviewSheet extends StatefulWidget {
  const PacerReviewSheet({
    super.key,
    required this.controller,
    required this.onRetry,
    this.recordedAudioPath,
    this.referenceAudioUrl,
  });

  final PacerController controller;
  final VoidCallback onRetry;
  final String? recordedAudioPath;
  final String? referenceAudioUrl;

  @override
  State<PacerReviewSheet> createState() => _PacerReviewSheetState();
}

enum _ReviewSource { recording, reference }

class _PacerReviewSheetState extends State<PacerReviewSheet> {
  AudioPlayer? _player;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;
  _ReviewSource? _activeSource;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _loading = false;
  String? _playbackError;

  String? get _recordingPath =>
      widget.recordedAudioPath ?? widget.controller.recordedAudioPath;

  bool get _hasReference =>
      widget.referenceAudioUrl != null &&
      widget.referenceAudioUrl!.startsWith('https://');

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final player = AudioPlayer();
    _player = player;
    _positionSub = player.positionStream.listen((pos) {
      if (mounted) {
        setState(() {
          _position = pos;
          _duration = player.duration ?? _duration;
        });
      }
    });
    _stateSub = player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        setState(() {
          _position = _duration;
        });
      } else {
        setState(() {});
      }
    });
    return player;
  }

  Future<void> _togglePlayback(_ReviewSource source) async {
    final player = _ensurePlayer();
    final isSameSource = _activeSource == source;
    final completed = player.processingState == ProcessingState.completed;

    if (isSameSource && player.playing && !completed) {
      await player.pause();
      return;
    }
    if (isSameSource && !completed && _duration > Duration.zero) {
      await player.play();
      return;
    }

    setState(() {
      _activeSource = source;
      _loading = true;
      _playbackError = null;
      _position = Duration.zero;
    });

    try {
      await player.stop();
      Duration? loaded;
      if (source == _ReviewSource.recording && _recordingPath != null) {
        loaded = await player.setFilePath(_recordingPath!);
      } else if (source == _ReviewSource.reference && _hasReference) {
        loaded = await player.setUrl(widget.referenceAudioUrl!);
      }
      if (!mounted) return;
      setState(() {
        _duration = loaded ?? Duration.zero;
        _loading = false;
      });
      await player.play();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playbackError = 'Không thể phát lại âm thanh lúc này.';
      });
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _stateSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final timeFormatted = PacerCalculator.formatDurationMs(
      controller.totalElapsedMs,
    );
    final hasRecording = _recordingPath != null && _recordingPath!.isNotEmpty;
    final isPlayingRecording =
        _activeSource == _ReviewSource.recording &&
        (_player?.playing ?? false) &&
        _player?.processingState != ProcessingState.completed;
    final isPlayingReference =
        _activeSource == _ReviewSource.reference &&
        (_player?.playing ?? false) &&
        _player?.processingState != ProcessingState.completed;
    final progress = _duration.inMilliseconds > 0
        ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(ShadowSpacing.xl),
      decoration: const BoxDecoration(
        color: ShadowColors.paper,
        borderRadius: BorderRadius.vertical(top: ShadowRadius.lg),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: ShadowColors.divider,
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
              ),
            ),
            const SizedBox(height: ShadowSpacing.lg),

            // Header
            const ShadowMetadataLabel('Hoàn thành bài đọc'),
            const SizedBox(height: ShadowSpacing.xs),
            Text(
              controller.passage.title,
              style: ShadowType.displayMedium.copyWith(fontSize: 22),
            ),
            const SizedBox(height: ShadowSpacing.lg),

            // Stats grid
            Row(
              children: [
                Expanded(
                  child: _ReviewStatCard(
                    label: 'TỐC ĐỘ',
                    value: controller.followingAudio
                        ? '${controller.audioSpeed}x'
                        : '${controller.wpm}',
                    unit: controller.followingAudio ? 'audio' : 'WPM',
                  ),
                ),
                const SizedBox(width: ShadowSpacing.md),
                Expanded(
                  child: _ReviewStatCard(
                    label: 'THỜI GIAN',
                    value: timeFormatted,
                    unit: 'phút',
                  ),
                ),
                const SizedBox(width: ShadowSpacing.md),
                Expanded(
                  child: _ReviewStatCard(
                    label: 'SỐ CÂU',
                    value: '${controller.totalSentences}',
                    unit: 'câu',
                  ),
                ),
              ],
            ),

            // Self-review recording playback card
            if (hasRecording) ...[
              const SizedBox(height: ShadowSpacing.lg),
              Container(
                padding: const EdgeInsets.all(ShadowSpacing.md),
                decoration: BoxDecoration(
                  color: ShadowColors.faint,
                  border: Border.all(color: ShadowColors.divider),
                  borderRadius: const BorderRadius.all(ShadowRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const ShadowMetadataLabel('Bản ghi giọng đọc của bạn'),
                        const Spacer(),
                        if (_duration > Duration.zero)
                          Text(
                            '${PacerCalculator.formatDurationMs(_position.inMilliseconds)} / ${PacerCalculator.formatDurationMs(_duration.inMilliseconds)}',
                            style: ShadowType.caption.copyWith(fontSize: 11),
                          ),
                      ],
                    ),
                    const SizedBox(height: ShadowSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _loading
                                ? null
                                : () => _togglePlayback(_ReviewSource.recording),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isPlayingRecording
                                  ? ShadowColors.ink
                                  : ShadowColors.paper,
                              foregroundColor: isPlayingRecording
                                  ? ShadowColors.paper
                                  : ShadowColors.ink,
                              side: const BorderSide(color: ShadowColors.ink),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(ShadowRadius.sm),
                              ),
                            ),
                            icon: Icon(
                              isPlayingRecording
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: Text(
                              isPlayingRecording
                                  ? 'TẠM DỪNG'
                                  : 'NGHE LẠI GIỌNG BẠN',
                              style: ShadowType.metadata.copyWith(
                                fontSize: 10,
                                color: isPlayingRecording
                                    ? ShadowColors.paper
                                    : ShadowColors.ink,
                              ),
                            ),
                          ),
                        ),
                        if (_hasReference) ...[
                          const SizedBox(width: ShadowSpacing.sm),
                          OutlinedButton(
                            onPressed: _loading
                                ? null
                                : () => _togglePlayback(_ReviewSource.reference),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isPlayingReference
                                  ? ShadowColors.ink
                                  : ShadowColors.paper,
                              foregroundColor: isPlayingReference
                                  ? ShadowColors.paper
                                  : ShadowColors.ink,
                              side: const BorderSide(
                                color: ShadowColors.divider,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(ShadowRadius.sm),
                              ),
                            ),
                            child: Text(
                              isPlayingReference ? 'DỪNG MẪU' : 'GIỌNG MẪU',
                              style: ShadowType.metadata.copyWith(
                                fontSize: 10,
                                color: isPlayingReference
                                    ? ShadowColors.paper
                                    : ShadowColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (_activeSource != null) ...[
                      const SizedBox(height: ShadowSpacing.sm),
                      ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(2),
                        ),
                        child: LinearProgressIndicator(
                          value: _loading ? null : progress,
                          minHeight: 4,
                          backgroundColor: ShadowColors.divider,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            ShadowColors.ink,
                          ),
                        ),
                      ),
                    ],
                    if (_playbackError != null) ...[
                      const SizedBox(height: ShadowSpacing.xs),
                      Text(
                        _playbackError!,
                        style: ShadowType.caption.copyWith(
                          color: ShadowColors.warning,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: ShadowSpacing.xl),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onRetry,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      side: const BorderSide(color: ShadowColors.ink),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(ShadowRadius.sm),
                      ),
                    ),
                    child: Text(
                      'LUYỆN LẠI',
                      style: ShadowType.metadata.copyWith(
                        color: ShadowColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: ShadowSpacing.md),
                Expanded(
                  child: ShadowCtaButton(
                    label: 'Đóng',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewStatCard extends StatelessWidget {
  const _ReviewStatCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ShadowSpacing.md),
      decoration: const BoxDecoration(
        color: ShadowColors.faint,
        borderRadius: BorderRadius.all(ShadowRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ShadowType.metadata.copyWith(fontSize: 9)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: ShadowType.title.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              Text(unit, style: ShadowType.metadata.copyWith(fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }
}
