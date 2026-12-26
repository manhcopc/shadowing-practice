import 'lesson_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart' hide Storage;
import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/lesson_catalog.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/shadow_passage_repository.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/models/shadow_mvp_models.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/presentation/pacer_practice_page.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/presentation/shadow_onboarding_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.setup();
    await setupLessonFixture();
  });

  testWidgets(
    'editorial onboarding walks through 3 slides and saves chosen level',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(home: ShadowOnboardingPage(isReplay: true)),
      );
      await tester.pumpAndSettle();

      // Slide 1
      expect(find.text('01 / 03'), findsOneWidget);
      expect(
        find.text('Luyện nói tiếng Anh theo nhịp tự nhiên.'),
        findsOneWidget,
      );

      await tester.tap(find.text('TIẾP TỤC'));
      await tester.pumpAndSettle();

      // Slide 2
      expect(find.text('02 / 03'), findsOneWidget);
      expect(
        find.text('Một không gian gọn cho mọi bước luyện.'),
        findsOneWidget,
      );

      await tester.tap(find.text('TIẾP TỤC'));
      await tester.pumpAndSettle();

      // Slide 3: pick B1 and complete
      expect(find.text('03 / 03'), findsOneWidget);
      await tester.tap(find.text('Trung cấp'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('BẮT ĐẦU LUYỆN TẬP'));
      await tester.pumpAndSettle();

      expect(Storage.shadowMvpOnboardingCompleted, isTrue);
      expect(getIt<LessonCatalog>().libraryLevelFilter, ShadowCefrLevel.b1);
    },
  );

  testWidgets(
    'pacer practice page shows 4-step spotlight coachmark on first visit and persists completion',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final passage = const ShadowPassageRepository().getFeaturedPassage();
      expect(Storage.shadowMvpCoachmarkSeen, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: PacerPracticePage(
            passageId: passage.id,
            enableAudioRecording: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1/4
      expect(find.text('HƯỚNG DẪN · 1/4'), findsOneWidget);
      expect(find.text('Khung đọc trung tâm'), findsOneWidget);

      await tester.tap(find.text('TIẾP THEO'));
      await tester.pumpAndSettle();

      // Step 2/4
      expect(find.text('HƯỚNG DẪN · 2/4'), findsOneWidget);
      expect(find.text('Chế độ đọc & Tốc độ'), findsOneWidget);

      await tester.tap(find.text('TIẾP THEO'));
      await tester.pumpAndSettle();

      // Step 3/4
      expect(find.text('HƯỚNG DẪN · 3/4'), findsOneWidget);
      expect(find.text('Nguồn phát & Điều khiển'), findsOneWidget);

      await tester.tap(find.text('TIẾP THEO'));
      await tester.pumpAndSettle();

      // Step 4/4
      expect(find.text('HƯỚNG DẪN · 4/4'), findsOneWidget);
      expect(find.text('Thu âm đồng bộ theo bài'), findsOneWidget);

      await tester.tap(find.text('BẮT ĐẦU LUYỆN'));
      await tester.pumpAndSettle();

      expect(find.text('HƯỚNG DẪN · 4/4'), findsNothing);
      expect(Storage.shadowMvpCoachmarkSeen, isTrue);

      // Re-open via help icon in header
      await tester.tap(find.byTooltip('Hướng dẫn'));
      await tester.pumpAndSettle();
      expect(find.text('HƯỚNG DẪN · 1/4'), findsOneWidget);

      // Skip closes cleanly
      await tester.tap(find.text('BỎ QUA'));
      await tester.pumpAndSettle();
      expect(find.text('HƯỚNG DẪN · 1/4'), findsNothing);
    },
  );
}
