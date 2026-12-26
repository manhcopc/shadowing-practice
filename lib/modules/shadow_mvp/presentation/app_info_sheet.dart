import 'package:flutter/material.dart';

import '../../../common/constants/constants.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../data/lesson_catalog.dart';
import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';
import 'shadow_onboarding_page.dart';

Future<void> showAppInfoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AppInfoSheet(),
  );
}

class _AppInfoSheet extends StatefulWidget {
  const _AppInfoSheet();

  @override
  State<_AppInfoSheet> createState() => _AppInfoSheetState();
}

class _AppInfoSheetState extends State<_AppInfoSheet> {
  late bool _showTranslation;

  @override
  void initState() {
    super.initState();
    _showTranslation = Storage.shadowMvpShowTranslation;
  }

  Future<void> _toggleTranslation(bool value) async {
    setState(() => _showTranslation = value);
    await Storage.setShadowMvpShowTranslation(value);
  }

  Future<void> _confirmResetProgress() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ShadowColors.paper,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(ShadowRadius.md),
        ),
        title: const Text('Xóa tiến độ luyện tập?', style: ShadowType.title),
        content: const Text(
          'Chuỗi ngày luyện, lịch sử bài đã hoàn thành và bài gần nhất sẽ được đặt lại về 0. Danh sách bài đã lưu vẫn giữ nguyên.',
          style: ShadowType.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'HỦY',
              style: ShadowType.metadata.copyWith(color: ShadowColors.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'ĐẶT LẠI',
              style: ShadowType.metadata.copyWith(color: ShadowColors.warning),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await Storage.setShadowMvpCompletedCounts({});
    await Storage.setShadowMvpLastPassageId(null);
    await Storage.setShadowMvpTotalPracticeSeconds(0);
    await Storage.setEchoPracticeDates([]);
    if (getIt.isRegistered<LessonCatalog>()) {
      getIt<LessonCatalog>().notifyProgressChanged();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đặt lại tiến độ luyện tập cục bộ.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showLegalDialog({required String title, required String body}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ShadowColors.paper,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(ShadowRadius.md),
        ),
        title: Text(title, style: ShadowType.title),
        content: SingleChildScrollView(
          child: Text(body, style: ShadowType.body),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'ĐÓNG',
              style: ShadowType.metadata.copyWith(color: ShadowColors.ink),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        ShadowSpacing.lg,
        ShadowSpacing.md,
        ShadowSpacing.lg,
        ShadowSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: ShadowColors.paper,
        borderRadius: BorderRadius.vertical(top: ShadowRadius.lg),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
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
            const ShadowMetadataLabel('Cài đặt & Thông tin'),
            const SizedBox(height: ShadowSpacing.xs),
            const Text(AppConstants.nameApp, style: ShadowType.displayMedium),
            const SizedBox(height: 2),
            const Text(
              'Phiên bản 1.0.0 · Editorial Shadowing Reader',
              style: ShadowType.caption,
            ),
            const SizedBox(height: ShadowSpacing.lg),
            const ShadowDivider(),

            // Preference: Show Vietnamese translation by default
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: ShadowColors.paper,
              activeTrackColor: ShadowColors.ink,
              title: Text(
                'Hiện bản dịch tiếng Việt mặc định',
                style: ShadowType.body.copyWith(fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Áp dụng khi mở bài ở cả chế độ Từng câu và Cuộn chữ.',
                style: ShadowType.caption,
              ),
              value: _showTranslation,
              onChanged: _toggleTranslation,
            ),
            const ShadowDivider(),

            // Replay Onboarding & Practice Coachmark
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.auto_stories_outlined,
                size: 20,
                color: ShadowColors.ink,
              ),
              title: const Text(
                'Xem lại màn hình giới thiệu',
                style: ShadowType.body,
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: ShadowColors.muted,
              ),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ShadowOnboardingPage(isReplay: true),
                  ),
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.help_outline_rounded,
                size: 20,
                color: ShadowColors.ink,
              ),
              title: const Text(
                'Bật lại hướng dẫn phòng luyện',
                style: ShadowType.body,
              ),
              onTap: () async {
                await Storage.setShadowMvpCoachmarkSeen(false);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Hướng dẫn sẽ hiện lại khi bạn mở bài luyện tiếp theo.',
                    ),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            const ShadowDivider(),

            // Legal & Privacy
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.privacy_tip_outlined,
                size: 20,
                color: ShadowColors.ink,
              ),
              title: const Text('Chính sách quyền riêng tư', style: ShadowType.body),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: ShadowColors.muted,
              ),
              onTap: () => _showLegalDialog(
                title: 'Chính sách quyền riêng tư',
                body:
                    'Shadowing Practice tôn trọng quyền riêng tư của bạn:\n\n'
                    '• Không yêu cầu tài khoản hay thu thập thông tin định danh cá nhân.\n'
                    '• Bản ghi âm giọng nói (khi bạn bật nút Thu âm) chỉ được lưu tạm ngay trên thiết bị để bạn tự nghe lại sau khi đọc xong và không bao giờ gửi lên máy chủ.\n'
                    '• Tiến độ luyện tập, chuỗi ngày và danh sách bài yêu thích chỉ lưu cục bộ trên máy.\n'
                    '• Ứng dụng chỉ kết nối HTTPS tới máy chủ bài học để tải nội dung văn bản và âm thanh giọng mẫu.',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.description_outlined,
                size: 20,
                color: ShadowColors.ink,
              ),
              title: const Text('Điều khoản sử dụng', style: ShadowType.body),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: ShadowColors.muted,
              ),
              onTap: () => _showLegalDialog(
                title: 'Điều khoản sử dụng',
                body:
                    'Shadowing Practice cung cấp các đoạn đọc ngắn và âm thanh mẫu phục vụ mục đích tự luyện phát âm và ngữ điệu tiếng Anh cá nhân.\n\n'
                    'Người dùng được toàn quyền sử dụng miễn phí các bài học công khai trong ứng dụng cho mục đích học tập phi thương mại.',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.restart_alt_rounded,
                size: 20,
                color: ShadowColors.warning,
              ),
              title: Text(
                'Đặt lại tiến độ luyện tập',
                style: ShadowType.body.copyWith(color: ShadowColors.warning),
              ),
              onTap: _confirmResetProgress,
            ),
            const SizedBox(height: ShadowSpacing.md),
            ShadowCtaButton(
              label: 'Đóng',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
