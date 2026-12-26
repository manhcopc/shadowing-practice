import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../pacer/pacer_controller.dart';

class ReferenceAudioControls extends StatefulWidget {
  const ReferenceAudioControls({super.key, required this.controller});
  final PacerController controller;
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
  String? _error;
  PacerController get pacer => widget.controller;
  late final StreamSubscription<Duration> _positions;
  late final StreamSubscription<PlayerState> _states;

  @override
  void initState() {
    super.initState();
    _positions = _player.positionStream.listen(_sync);
    _states = _player.playerStateStream.listen((_) {
      if (mounted && _track != null && !_loading) {
        _sync(_player.position);
        setState(() {});
      }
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
      if (!mounted || version != _version) return;
      setState(() => _loading = false);
      if (play) await _player.play();
    } catch (_) {
      if (mounted && version == _version) {
        await _stop();
        if (mounted) {
          setState(() => _error = 'Could not play audio. Try again.');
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
    await pacer.reset();
    await _player.stop();
  }

  @override
  void dispose() {
    ++_version;
    pacer.onAudioSeek = null;
    _positions.cancel();
    _states.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_track == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null) Text(_error!),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: () => _load(_Track.passage, 0),
                icon: const Icon(Icons.headphones),
                label: const Text('Nghe toàn bài'),
              ),
              TextButton(
                onPressed: () => _load(_Track.sentence, pacer.currentIndex),
                child: const Text('Nghe câu'),
              ),
            ],
          ),
        ],
      );
    }
    final done = _player.processingState == ProcessingState.completed;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: 'Câu trước',
          onPressed: !_loading && pacer.currentIndex > 0
              ? () => _load(_track!, pacer.currentIndex - 1)
              : null,
          icon: const Icon(Icons.skip_previous),
        ),
        IconButton(
          tooltip: 'Phát / tạm dừng',
          onPressed: _loading
              ? null
              : () async {
                  if (done) {
                    await _load(_track!, _track == _Track.passage ? 0 : _index);
                  } else if (_player.playing) {
                    await _player.pause();
                  } else {
                    await _player.play();
                  }
                },
          icon: _loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(!done && _player.playing ? Icons.pause : Icons.play_arrow),
        ),
        IconButton(
          tooltip: 'Câu sau',
          onPressed: !_loading && pacer.currentIndex + 1 < pacer.totalSentences
              ? () => _load(_track!, pacer.currentIndex + 1)
              : null,
          icon: const Icon(Icons.skip_next),
        ),
        TextButton(onPressed: _stop, child: const Text('Đọc theo WPM')),
      ],
    );
  }
}
