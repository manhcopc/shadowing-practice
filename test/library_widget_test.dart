import 'lesson_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart' hide Storage;
import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/library/level_page.dart';
import 'package:rvc_mobile_application/modules/library/library_page.dart';
import 'package:rvc_mobile_application/modules/practice/practice_page.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/lesson_catalog.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/models/shadow_mvp_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.setup();
    await setupLessonFixture();
  });

  testWidgets('level page lists CEFR levels and tapping active level updates filter', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LevelPage()));
    await tester.pumpAndSettle();

    expect(find.text('Cấp độ'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('ĐỀ XUẤT'), findsOneWidget);

    await tester.tap(find.text('Mở danh sách bài A1'));
    await tester.pumpAndSettle();

    expect(getIt<LessonCatalog>().libraryLevelFilter, ShadowCefrLevel.a1);
  });

  testWidgets('library page supports search and filters without duplicate hero', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));
    await tester.pumpAndSettle();

    expect(find.text('Thư viện'), findsOneWidget);
    expect(find.text('Keep Moving'), findsOneWidget);
    expect(find.text('MOTIVATION'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'no-match-xyz');
    await tester.pumpAndSettle();

    expect(
      find.text('Không tìm thấy bài đọc phù hợp với bộ lọc hiện tại.'),
      findsOneWidget,
    );
  });

  testWidgets('practice page renders quick drills by topic and saved section', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PracticePage()));
    await tester.pumpAndSettle();

    expect(find.text('Luyện tập'), findsOneWidget);
    expect(find.text('Không gian luyện nói'), findsOneWidget);
    expect(find.text('LUYỆN NHANH THEO CHỦ ĐỀ'), findsOneWidget);
    expect(find.text('Keep Moving'), findsOneWidget);
    expect(find.text('Chưa có bài đọc nào được lưu'), findsOneWidget);
  });
}
