import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../common/constants/constants.dart';
import '../../../common/generated/assets.gen.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../data/lesson_catalog.dart';
import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';
import '../models/shadow_mvp_models.dart';

@RoutePage()
class ShadowOnboardingPage extends StatefulWidget {
  const ShadowOnboardingPage({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  State<ShadowOnboardingPage> createState() => _ShadowOnboardingPageState();
}

class _ShadowOnboardingPageState extends State<ShadowOnboardingPage> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  ShadowCefrLevel? _selectedLevel = ShadowCefrLevel.a2;

  static const int _totalPages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete({bool applySelectedLevel = true}) async {
    await Storage.setShadowMvpOnboardingCompleted(true);
    if (applySelectedLevel && getIt.isRegistered<LessonCatalog>()) {
      if (_selectedLevel == null) {
        getIt<LessonCatalog>().setLibraryFilters(
          clearLevel: true,
          favoritesOnly: false,
        );
      } else {
        getIt<LessonCatalog>().setLibraryFilters(
          level: _selectedLevel,
          favoritesOnly: false,
        );
      }
    }
    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).maybePop();
      return;
    }
    try {
      context.router.replace(const MainRoute());
    } catch (_) {
      Navigator.of(context).maybePop();
    }
  }

  void _next() {
    if (_pageIndex < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  void _back() {
    if (_pageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _totalPages - 1;

    return ShadowEditorialScaffold(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ShadowSpacing.lg,
          ShadowSpacing.md,
          ShadowSpacing.lg,
          ShadowSpacing.lg,
        ),
        child: Column(
          children: [
            // Top bar: step indicator + skip
            Row(
              children: [
                Text(
                  '0${_pageIndex + 1} / 0$_totalPages',
                  style: ShadowType.metadata.copyWith(color: ShadowColors.ink),
                ),
                const SizedBox(width: ShadowSpacing.md),
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                    child: LinearProgressIndicator(
                      value: (_pageIndex + 1) / _totalPages,
                      minHeight: 3,
                      backgroundColor: ShadowColors.divider,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        ShadowColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: ShadowSpacing.md),
                TextButton(
                  onPressed: () => _complete(applySelectedLevel: false),
                  style: TextButton.styleFrom(
                    foregroundColor: ShadowColors.muted,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'BỎ QUA',
                    style: ShadowType.metadata.copyWith(
                      color: ShadowColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ShadowSpacing.lg),

            // Slides
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                children: [
                  const _WelcomeSlide(),
                  const _MethodSlide(),
                  _LevelPickSlide(
                    selected: _selectedLevel,
                    onSelected: (level) =>
                        setState(() => _selectedLevel = level),
                  ),
                ],
              ),
            ),

            const SizedBox(height: ShadowSpacing.md),

            // Bottom navigation row
            Row(
              children: [
                if (_pageIndex > 0) ...[
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: _back,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: ShadowColors.divider),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(ShadowRadius.sm),
                        ),
                      ),
                      child: Text(
                        'QUAY LẠI',
                        style: ShadowType.metadata.copyWith(
                          color: ShadowColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: ShadowSpacing.sm),
                ],
                Expanded(
                  flex: 3,
                  child: ShadowCtaButton(
                    label: isLast ? 'Bắt đầu luyện tập' : 'Tiếp tục',
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeSlide extends StatelessWidget {
  const _WelcomeSlide();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShadowPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                      child: Assets.images.logoApp.image(
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: ShadowSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          ShadowMetadataLabel(AppConstants.nameApp),
                          SizedBox(height: 2),
                          Text(
                            'Phương pháp luyện nói Shadowing',
                            style: ShadowType.title,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ShadowSpacing.lg),
                const ShadowDivider(),
                const SizedBox(height: ShadowSpacing.lg),
                Wrap(
                  spacing: ShadowSpacing.sm,
                  runSpacing: ShadowSpacing.sm,
                  children: const [
                    ShadowPill(label: 'Nghe giọng chuẩn', selected: true),
                    ShadowPill(label: 'Nói đuổi theo nhịp'),
                    ShadowPill(label: 'Luyện ngữ điệu'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: ShadowSpacing.xl),
          const Text(
            'Luyện nói tiếng Anh theo nhịp tự nhiên.',
            style: ShadowType.displayLarge,
          ),
          const SizedBox(height: ShadowSpacing.md),
          const Text(
            'Nghe và lặp lại ngay sau giọng mẫu qua các đoạn văn ngắn hằng ngày giúp bạn hình thành phản xạ nối âm, ngắt nghỉ và ngữ điệu mượt mà mà không cần học thuộc.',
            style: ShadowType.body,
          ),
        ],
      ),
    );
  }
}

class _MethodSlide extends StatelessWidget {
  const _MethodSlide();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Một không gian gọn cho mọi bước luyện.',
            style: ShadowType.displayLarge,
          ),
          const SizedBox(height: ShadowSpacing.sm),
          const Text(
            'Tất cả công cụ bạn cần nằm gọn trên một màn hình đọc duy nhất:',
            style: ShadowType.body,
          ),
          const SizedBox(height: ShadowSpacing.lg),
          const _FeatureHighlightCard(
            index: '01',
            icon: Icons.view_day_outlined,
            title: 'Hai chế độ đọc: Từng câu & Cuộn chữ',
            description:
                'Tập trung sửa phát âm từng câu riêng lẻ hoặc đọc đuổi liên tục cả bài kèm bản dịch tiếng Việt bật/tắt nhanh.',
          ),
          const SizedBox(height: ShadowSpacing.sm),
          const _FeatureHighlightCard(
            index: '02',
            icon: Icons.speed_rounded,
            title: 'Tốc độ 0.75x–1.15x & Lặp câu khó',
            description:
                'Chậm lại khi mới làm quen, lặp liên tục câu dài rồi tăng dần tốc độ đọc theo WPM khi đã trôi chảy.',
          ),
          const SizedBox(height: ShadowSpacing.sm),
          const _FeatureHighlightCard(
            index: '03',
            icon: Icons.mic_none_rounded,
            title: 'Thu âm đồng bộ để tự đối chiếu',
            description:
                'Bật Thu âm trước khi phát — ứng dụng tự ghi giọng bạn trọn bài để nghe lại và so trực tiếp với giọng mẫu.',
          ),
        ],
      ),
    );
  }
}

class _FeatureHighlightCard extends StatelessWidget {
  const _FeatureHighlightCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String index;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ShadowPanel(
      padding: const EdgeInsets.all(ShadowSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: ShadowColors.faint,
              borderRadius: BorderRadius.all(ShadowRadius.sm),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: ShadowColors.ink),
          ),
          const SizedBox(width: ShadowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$index · $title',
                  style: ShadowType.title.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(description, style: ShadowType.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelPickSlide extends StatelessWidget {
  const _LevelPickSlide({required this.selected, required this.onSelected});

  final ShadowCefrLevel? selected;
  final ValueChanged<ShadowCefrLevel?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chọn trình độ khởi đầu của bạn.',
            style: ShadowType.displayLarge,
          ),
          const SizedBox(height: ShadowSpacing.sm),
          const Text(
            'Bạn có thể đổi cấp độ bất cứ lúc nào trong Thư viện.',
            style: ShadowType.body,
          ),
          const SizedBox(height: ShadowSpacing.lg),
          _LevelChoiceTile(
            code: 'A2',
            title: 'Sơ trung cấp',
            subtitle: 'Câu ngắn, tốc độ vừa phải — phù hợp để làm quen nhịp nói.',
            badge: 'Đề xuất',
            selected: selected == ShadowCefrLevel.a2,
            onTap: () => onSelected(ShadowCefrLevel.a2),
          ),
          const SizedBox(height: ShadowSpacing.sm),
          _LevelChoiceTile(
            code: 'B1',
            title: 'Trung cấp',
            subtitle: 'Đoạn kể tự nhiên hơn, tập trung nối âm và ngữ điệu.',
            selected: selected == ShadowCefrLevel.b1,
            onTap: () => onSelected(ShadowCefrLevel.b1),
          ),
          const SizedBox(height: ShadowSpacing.sm),
          _LevelChoiceTile(
            code: 'B2',
            title: 'Trung cao cấp',
            subtitle: 'Chủ đề công nghệ & quan điểm, giữ nhịp ổn định ở câu dài.',
            selected: selected == ShadowCefrLevel.b2,
            onTap: () => onSelected(ShadowCefrLevel.b2),
          ),
          const SizedBox(height: ShadowSpacing.sm),
          _LevelChoiceTile(
            code: 'ALL',
            title: 'Xem tất cả cấp độ',
            subtitle: 'Khám phá trọn bộ thư viện mà không lọc sẵn.',
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
        ],
      ),
    );
  }
}

class _LevelChoiceTile extends StatelessWidget {
  const _LevelChoiceTile({
    required this.code,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String title;
  final String subtitle;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: const BorderRadius.all(ShadowRadius.md),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(ShadowSpacing.md),
          decoration: BoxDecoration(
            color: selected ? ShadowColors.ink : ShadowColors.paper,
            borderRadius: const BorderRadius.all(ShadowRadius.md),
            border: Border.all(
              color: selected ? ShadowColors.ink : ShadowColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? ShadowColors.paper.withValues(alpha: 0.14)
                      : ShadowColors.faint,
                  borderRadius: const BorderRadius.all(ShadowRadius.sm),
                ),
                alignment: Alignment.center,
                child: Text(
                  code,
                  style: ShadowType.title.copyWith(
                    fontSize: 15,
                    color: selected ? ShadowColors.paper : ShadowColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: ShadowSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: ShadowType.title.copyWith(
                            fontSize: 15,
                            color: selected
                                ? ShadowColors.paper
                                : ShadowColors.ink,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: ShadowSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? ShadowColors.paper
                                  : ShadowColors.faint,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(4),
                              ),
                            ),
                            child: Text(
                              badge!.toUpperCase(),
                              style: ShadowType.metadata.copyWith(
                                fontSize: 9,
                                color: ShadowColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: ShadowType.caption.copyWith(
                        color: selected
                            ? ShadowColors.paper.withValues(alpha: 0.78)
                            : ShadowColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
