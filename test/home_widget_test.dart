import 'lesson_fixture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart' hide Storage;
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/home/page/home_page.dart';
import 'package:rvc_mobile_application/modules/shadow_mvp/data/practice_progress_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.setup();
    await setupLessonFixture();
  });

  testWidgets('home loads shadow mvp content in unified Vietnamese UI', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Shadowing Practice'), findsOneWidget);
    expect(find.text('Nói tự nhiên hơn mỗi ngày.'), findsOneWidget);
    expect(find.text('BÀI GỢI Ý HÔM NAY'), findsOneWidget);
    expect(find.text('Keep Moving'), findsOneWidget);
    expect(find.text('BẮT ĐẦU LUYỆN'), findsWidgets);
  });

  testWidgets('home updates hero and streak stats after recording completion', (
    tester,
  ) async {
    final now = DateTime.now();
    await PracticeProgressStore.recordCompletion(
      passageId: 'motivation-a1-keep-moving',
      durationSeconds: 75,
      now: now.subtract(const Duration(days: 1)),
    );
    await PracticeProgressStore.recordCompletion(
      passageId: 'motivation-a1-keep-moving',
      durationSeconds: 60,
      now: now,
    );

    expect(PracticeProgressStore.currentStreak(now: now), 2);
    expect(
      PracticeProgressStore.completedCountFor('motivation-a1-keep-moving'),
      2,
    );

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('TIẾP TỤC LUYỆN GẦN NHẤT'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1/12'), findsOneWidget);
  });

  testWidgets('home opens app info & privacy sheet cleanly', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cài đặt & thông tin'));
    await tester.pumpAndSettle();

    expect(find.text('CÀI ĐẶT & THÔNG TIN'), findsOneWidget);
    expect(find.text('Chính sách quyền riêng tư'), findsOneWidget);
    expect(find.text('Điều khoản sử dụng'), findsOneWidget);
  });
}
