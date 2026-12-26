import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _isPaused = false;
  String? _currentPath;

  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  bool get hasActiveSession => _isRecording || _isPaused;
  String? get lastRecordingPath => _currentPath;

  Future<({bool granted, String? error})> checkPermission() async {
    try {
      final granted = await _recorder.hasPermission();
      if (!granted) {
        return (
          granted: false,
          error: 'Vui lòng cấp quyền Micro trong Cài đặt để thu âm.',
        );
      }
      return (granted: true, error: null);
    } catch (_) {
      return (
        granted: false,
        error: 'Không thể kiểm tra quyền Micro trên thiết bị này.',
      );
    }
  }

  Future<({bool started, String? error})> start(String passageId) async {
    try {
      final perm = await checkPermission();
      if (!perm.granted) {
        return (started: false, error: perm.error);
      }

      if (hasActiveSession) {
        await cancel();
      }

      final tempDir = await getTemporaryDirectory();
      final safeId = passageId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final filePath = p.join(
        tempDir.path,
        'shadow_${safeId}_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );
      _isRecording = true;
      _isPaused = false;
      _currentPath = filePath;
      return (started: true, error: null);
    } catch (_) {
      _isRecording = false;
      _isPaused = false;
      return (
        started: false,
        error: 'Không thể bắt đầu thu âm trên thiết bị này.',
      );
    }
  }

  Future<void> pause() async {
    if (!_isRecording || _isPaused) return;
    try {
      await _recorder.pause();
      _isRecording = false;
      _isPaused = true;
    } catch (_) {}
  }

  Future<void> resume() async {
    if (!_isPaused) return;
    try {
      await _recorder.resume();
      _isRecording = true;
      _isPaused = false;
    } catch (_) {}
  }

  Future<String?> stop() async {
    if (!hasActiveSession) return _currentPath;
    try {
      final stoppedPath = await _recorder.stop();
      _isRecording = false;
      _isPaused = false;
      final candidate = stoppedPath ?? _currentPath;
      if (candidate != null && await File(candidate).exists()) {
        _currentPath = candidate;
        return candidate;
      }
      return null;
    } catch (_) {
      _isRecording = false;
      _isPaused = false;
      return null;
    }
  }

  Future<void> cancel() async {
    if (!hasActiveSession) return;
    try {
      await _recorder.cancel();
    } catch (_) {
      try {
        await _recorder.stop();
      } catch (_) {}
    }
    _isRecording = false;
    _isPaused = false;
    _currentPath = null;
  }

  Future<void> dispose() async {
    if (hasActiveSession) {
      await cancel();
    }
    try {
      await _recorder.dispose();
    } catch (_) {}
  }
}
