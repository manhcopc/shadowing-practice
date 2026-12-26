import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/lesson_api.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/lesson_catalog.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/shadow_passage_repository.dart';

class FixtureLessonApi implements LessonApi {
  final seed = const ShadowPassageRepository();
  @override
  Future<LessonResponse> topics() async => LessonResponse([
    for (final topic in seed.topics) {'id': topic.id, 'title': topic.label},
  ]);
  @override
  Future<LessonResponse> passages() async => LessonResponse([
    for (final p in seed.getPassages())
      {
        'id': p.id,
        'title': p.title,
        'description': p.description,
        'level': p.level.code,
        'topic_id': p.topic.id,
        'default_wpm': 110,
        'duration_sec': p.durationMs / 1000,
        'sentences': [
          for (final entry in p.sentences.indexed)
            {
              'text': entry.$2.text,
              'order': entry.$1 + 1,
              'translation': entry.$2.translation,
              'duration_sec': entry.$2.duration.inMilliseconds / 1000,
            },
        ],
      },
  ]);
  @override
  Future<LessonResponse> passage(String id) async => LessonResponse(
    (await passages()).data.firstWhere((row) => row['id'] == id),
  );
}

Future<void> setupLessonFixture() async {
  if (getIt.isRegistered<LessonCatalog>()) {
    await getIt.unregister<LessonCatalog>();
  }
  getIt.registerSingleton(LessonCatalog(FixtureLessonApi()));
}
