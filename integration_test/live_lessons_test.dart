import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/library/library_page.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/lesson_catalog.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/presentation/pacer_practice_page.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/pacer/widgets/sentence_focus_view.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('published lesson loads and both audio tracks play', (
    tester,
  ) async {
    await Storage.setup();
    await Storage.setShadowMvpCoachmarkSeen(true);
    final catalog = LessonCatalog.configured();
    getIt.registerSingleton(catalog);
    addTearDown(() => getIt.unregister<LessonCatalog>());
    final repo = await catalog.load();
    expect(repo.getPassages().any((p) => p.id == 'pas_coffee_01'), isTrue);
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));
    await tester.pumpAndSettle();
    expect(find.text('Thư viện'), findsOneWidget);
    final p = await catalog.detail('pas_coffee_01');
    expect(p.sentences.length, 5);
    expect(p.durationMs, 34750);
    await tester.pumpWidget(
      const MaterialApp(home: PacerPracticePage(passageId: 'pas_coffee_01')),
    );
    Future<void> waitFor(bool Function() ready) async {
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (ready()) return;
      }
      fail('Timed out waiting for lesson or playback');
    }

    await waitFor(() => find.byType(SentenceFocusView).evaluate().isNotEmpty);
    final controller = tester
        .widget<SentenceFocusView>(find.byType(SentenceFocusView))
        .controller;
    await tester.tap(find.text('Nghe toàn bài'));
    await waitFor(
      () => controller.followingAudio && controller.totalElapsedMs > 100,
    );
    await tester.tap(find.byTooltip('Phát / tạm dừng'));
    await waitFor(() => controller.isPaused);
    await tester.tap(find.byTooltip('Câu sau'));
    await waitFor(() => controller.currentIndex == 1);
    await tester.tap(find.text('Đọc theo WPM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CUỘN CHỮ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nghe câu'));
    await waitFor(
      () => controller.isRunning && controller.totalElapsedMs > 100,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
