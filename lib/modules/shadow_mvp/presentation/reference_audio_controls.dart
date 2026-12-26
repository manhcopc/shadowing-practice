import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../design/shadow_design_tokens.dart';
import '../pacer/pacer_controller.dart';

class ReferenceAudioControls extends StatefulWidget {
  const ReferenceAudioControls({
    super.key,
    required this.controller,
    required this.wpmControls,
    this.onFinish,
  });

  final PacerController controller;
  final Widget wpmControls;
  final VoidCallback? onFinish;

  @override
  State<ReferenceAudioControls> createState() => _ReferenceAudioControlsState();
}

enum _Track { passage, sentence }

class _ReferenceAudioControlsState extends State<ReferenceAudioControls> {
  final _player = AudioPlayer();
  _Track? _track;
  int _index = 0;
  int _version = 0;
  bool _loading = false;
  bool _loop = false;
  bool _passageCompletedFired = false;
  String? _error;
  PacerController get pacer => widget.controller;
  late final StreamSubscription<Duration> _positions;
  late final StreamSubscription<PlayerState> _states;

  @override
  void initState() {
    super.initState();
    _positions = _player.positionStream.listen(_sync);
    _states = _player.playerStateStream.listen((state) {
      if (!mounted || _track == null || _loading) return;
      _sync(_player.position);
      if (_track == _Track.passage &&
          !_loop &&
          state.processingState == ProcessingState.completed &&
          !_passageCompletedFired) {
        _passageCompletedFired = true;
        widget.onFinish?.call();
      }
      setState(() {});
    });
  }

  void _sync(Duration position) {
    if (!mounted || _track == null || _loading) return;
    final sentence = pacer.passage.sentences[_index];
    final absolute = _track == _Track.sentence
        ? sentence.startMs +
              position.inMilliseconds.clamp(0, sentence.duration.inMilliseconds)
        : position.inMilliseconds;
    pacer.syncReference(
      absolute,
      playing:
          _player.playing &&
          _player.processingState != ProcessingState.completed,
    );
  }

  Future<void> _applySpeed(double speed) async {
    try {
      await _player.setSpeed(speed);
    } catch (_) {}
  }

  Future<void> _toggleLoop() async {
    final next = !_loop;
    setState(() => _loop = next);
    try {
      await _player.setLoopMode(next ? LoopMode.one : LoopMode.off);
    } catch (_) {}
  }

  Future<void> _load(_Track track, int index, {bool play = true}) async {
    final sentence = pacer.passage.sentences[index];
    final url = track == _Track.passage
        ? pacer.passage.audioPath
        : sentence.audioUrl;
    if (url == null) return;
    final version = ++_version;
    setState(() {
      _track = track;
      _index = index;
      _loading = true;
      _passageCompletedFired = false;
      _error = null;
    });
    pacer.onAudioSeek = (target) => _load(
      track,
      target,
      play:
          !_loading &&
          _player.playing &&
          _player.processingState != ProcessingState.completed,
    );
    pacer.onAudioSpeedChanged = _applySpeed;
    pacer.syncReference(sentence.startMs, playing: false);
    try {
      await _player.pause();
      if (!mounted || version != _version) return;
      await _player.setAudioSource(
        AudioSource.uri(Uri.parse(url)),
        initialPosition: Duration(
          milliseconds: track == _Track.passage ? sentence.startMs : 0,
        ),
      );
      await _player.setSpeed(pacer.audioSpeed);
      await _player.setLoopMode(_loop ? LoopMode.one : LoopMode.off);
      if (!mounted || version != _version) return;
      setState(() => _loading = false);
      if (play) await _player.play();
    } catch (_) {
      if (mounted && version == _version) {
        await _stop();
        if (mounted) {
          setState(() => _error = 'Không thể phát âm thanh. Vui lòng thử lại.');
        }
      }
    }
  }

  Future<void> _stop() async {
    ++_version;
    setState(() {
      _track = null;
      _loading = false;
    });
    pacer.onAudioSeek = null;
    pacer.onAudioSpeedChanged = null;
    await pacer.reset();
    await _player.stop();
  }

  @override
  void dispose() {
    ++_version;
    pacer.onAudioSeek = null;
    pacer.onAudioSpeedChanged = null;
    _positions.cancel();
    _states.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _player.processingState == ProcessingState.completed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_error != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              _error!,
              style: ShadowType.caption.copyWith(
                fontSize: 11,
                color: ShadowColors.warning,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],

        // Editorial Segmented Toggle: Đọc theo WPM | Nghe toàn bài | Nghe câu
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: ShadowColors.faint,
            border: Border.all(color: ShadowColors.divider),
            borderRadius: const BorderRadius.all(ShadowRadius.sm),
          ),
          child: Row(
            children: [
              Expanded(
                child: _AudioSegment(
                  label: 'Đọc theo WPM',
                  selected: _track == null,
                  onTap: _track == null ? null : _stop,
                ),
              ),
              Expanded(
                child: _AudioSegment(
                  label: 'Nghe toàn bài',
                  selected: _track == _Track.passage,
                  onTap: () => _load(_Track.passage, 0),
                ),
              ),
              Expanded(
                child: _AudioSegment(
                  label: 'Nghe câu',
                  selected: _track == _Track.sentence,
                  onTap: () => _load(_Track.sentence, pacer.currentIndex),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: ShadowSpacing.sm),

        if (_track == null)
          widget.wpmControls
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: _loop ? 'Tắt lặp lại' : 'Lặp lại',
                iconSize: 20,
                color: _loop ? ShadowColors.ink : ShadowColors.muted,
                visualDensity: VisualDensity.compact,
                onPressed: _toggleLoop,
                icon: Icon(
                  _loop ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Câu trước',
                iconSize: 24,
                color: ShadowColors.ink,
                disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
                visualDensity: VisualDensity.compact,
                onPressed: !_loading && pacer.currentIndex > 0
                    ? () => _load(_track!, pacer.currentIndex - 1)
                    : null,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              Tooltip(
                message: 'Phát / tạm dừng',
                child: GestureDetector(
                  onTap: _loading
                      ? null
                      : () async {
                          if (done) {
                            await _load(
                              _track!,
                              _track == _Track.passage ? 0 : _index,
                            );
                          } else if (_player.playing) {
                            await _player.pause();
                          } else {
                            await _player.play();
                          }
                        },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: ShadowColors.cta,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: _loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ShadowColors.paper,
                            ),
                          )
                        : Icon(
                            !done && _player.playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: ShadowColors.paper,
                            size: 26,
                          ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Câu sau',
                iconSize: 24,
                color: ShadowColors.ink,
                disabledColor: ShadowColors.muted.withValues(alpha: 0.35),
                visualDensity: VisualDensity.compact,
                onPressed:
                    !_loading && pacer.currentIndex + 1 < pacer.totalSentences
                    ? () => _load(_track!, pacer.currentIndex + 1)
                    : null,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              IconButton(
                tooltip: 'Hoàn thành bài đọc',
                iconSize: 20,
                color: ShadowColors.ink,
                visualDensity: VisualDensity.compact,
                onPressed: widget.onFinish == null
                    ? null
                    : () async {
                        await _player.pause();
                        widget.onFinish!();
                      },
                icon: const Icon(Icons.check_circle_outline_rounded),
              ),
            ],
          ),
      ],
    );
  }
}

class _AudioSegment extends StatelessWidget {
  const _AudioSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? ShadowColors.ink : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ShadowType.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? ShadowColors.paper : ShadowColors.graphite,
          ),
        ),
      ),
    );
  }
}
