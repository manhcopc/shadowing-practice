import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../common/constants/constants.dart';
import 'lesson_api.dart';
import 'shadow_passage_repository.dart';
import '../models/shadow_mvp_models.dart';

class LessonCatalog extends ChangeNotifier {
  LessonCatalog(this.api, {this.isConfigured = true});
  factory LessonCatalog.configured() {
    const overrideUrl = String.fromEnvironment('SHADOW_API_URL');
    const overrideKey = String.fromEnvironment('SHADOW_API_KEY');
    final envUrl = dotenv.isInitialized ? dotenv.env['SHADOW_API_URL'] : null;
    final envKey = dotenv.isInitialized ? dotenv.env['SHADOW_API_KEY'] : null;
    final url = overrideUrl.isNotEmpty
        ? overrideUrl
        : (envUrl != null && envUrl.isNotEmpty
              ? envUrl
              : AppConstants.defaultShadowApiUrl);
    final key = overrideKey.isNotEmpty ? overrideKey : (envKey ?? '');
    return LessonCatalog(
      LessonApi(
        Dio(
          BaseOptions(
            baseUrl: url,
            headers: {
              'x-api-key': key,
              'Accept': 'application/json',
              'User-Agent': 'ShadowingPractice/1.0',
            },
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ),
      ),
      isConfigured: key.isNotEmpty,
    );
  }
  final LessonApi api;
  final bool isConfigured;
  Future<ShadowPassageRepository>? _catalog;
  Map<String, ShadowPassageTopic> _topics = {};
  ShadowCefrLevel? _libraryLevelFilter;
  bool _libraryFavoritesOnly = false;

  ShadowCefrLevel? get libraryLevelFilter => _libraryLevelFilter;
  bool get libraryFavoritesOnly => _libraryFavoritesOnly;

  void setLibraryFilters({
    ShadowCefrLevel? level,
    bool clearLevel = false,
    bool? favoritesOnly,
  }) {
    final nextLevel = clearLevel ? null : (level ?? _libraryLevelFilter);
    final nextFav = favoritesOnly ?? _libraryFavoritesOnly;
    if (nextLevel == _libraryLevelFilter && nextFav == _libraryFavoritesOnly) {
      return;
    }
    _libraryLevelFilter = nextLevel;
    _libraryFavoritesOnly = nextFav;
    notifyListeners();
  }

  Future<ShadowPassageRepository> load() => _catalog ??= _load();

  Future<ShadowPassageRepository> refresh() {
    _catalog = _load();
    notifyListeners();
    return _catalog!;
  }

  void retry() {
    _catalog = null;
    notifyListeners();
  }

  void notifyProgressChanged() {
    notifyListeners();
  }

  Future<void> favorite(String id) async {
    final repository = await load();
    await repository.toggleFavorite(id);
    notifyListeners();
  }

  Future<ShadowPassageRepository> _load() async {
    final results = await Future.wait([api.topics(), api.passages()]);
    final topics = (results.first.data as List).cast<Map<String, dynamic>>();
    _topics = {
      for (final t in topics)
        t['id'] as String: ShadowPassageTopic(t['id'], t['title']),
    };
    final rows = (results.last.data as List).cast<Map<String, dynamic>>();
    return ShadowPassageRepository.remote(
      rows
          .where((p) => _topics.containsKey(p['topic_id']))
          .map(_parse)
          .toList(),
      _topics.values.toList(),
    );
  }

  Future<ShadowPassage> detail(String id) async {
    await load();
    final response = await api.passage(Uri.encodeComponent(id));
    return _parse(response.data);
  }

  ShadowPassage _parse(Map<String, dynamic> row) {
    final raw = (row['sentences'] as List).cast<Map<String, dynamic>>();
    if (raw.isEmpty) throw const FormatException('Empty passage');
    int ms(dynamic seconds) => ((seconds as num? ?? 0) * 1000).round();
    final full = ms(row['duration_sec']);
    final speech = raw.fold<int>(0, (sum, s) => sum + ms(s['duration_sec']));
    // Kokoro inserts an equal pause between sentences in the full track.
    final gap = raw.length == 1
        ? 0
        : ((full - speech).clamp(0, full) / (raw.length - 1)).round();
    var cursor = 0;
    final sentences = raw.map((s) {
      final start = cursor;
      final end = start + ms(s['duration_sec']);
      cursor = end + gap;
      return ShadowPassageSentence(
        id: "${row['id']}_${s['order']}",
        passageId: row['id'],
        text: s['text'],
        translation: s['translation'],
        startMs: start,
        endMs: end,
        audioUrl: s['audio_url'],
        phraseSegments: [],
        wordTimestamps: [],
        vocabulary: [],
        phrases: [],
        grammarPoints: [],
      );
    }).toList();
    return ShadowPassage(
      id: row['id'],
      title: row['title'],
      description: row['description'],
      level: ShadowCefrLevel.values.byName(
        (row['level'] as String).toLowerCase(),
      ),
      topic:
          _topics[row['topic_id']] ??
          ShadowPassageTopic(row['topic_id'], row['topic_id']),
      defaultWpm: row['default_wpm'],
      durationMs: full,
      audioPath: row['audio_url'] ?? '',
      transcript: sentences.map((s) => s.text).join(' '),
      translation: sentences.map((s) => s.translation).join(' '),
      sentences: sentences,
      vocabulary: [],
      phrases: [],
      grammarPoints: [],
    );
  }
}
