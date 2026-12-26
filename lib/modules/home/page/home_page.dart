import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../../shadow_mvp/data/lesson_catalog.dart';
import '../../shadow_mvp/data/practice_progress_store.dart';
import '../../shadow_mvp/presentation/app_info_sheet.dart';
import '../../shadow_mvp/presentation/catalog_view.dart';
import '../../shadow_mvp/shadow_mvp.dart';

@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _openLevels(BuildContext context) async {
    final picked = await context.router.push<ShadowCefrLevel>(
      const LevelRoute(),
    );
    if (picked != null && context.mounted) {
      _switchTab(context, 1, const LibraryRoute());
    }
  }

  void _switchTab(BuildContext context, int index, PageRouteInfo fallback) {
    try {
      AutoTabsRouter.of(context).setActiveIndex(index);
    } catch (_) {
      context.router.push(fallback);
    }
  }

  @override
  Widget build(BuildContext context) => CatalogView(
    builder: (repository) {
      final passages = repository.getPassages();
      final lastPassageId = PracticeProgressStore.lastPassageId;
      final heroPassage = lastPassageId == null
          ? repository.getFeaturedPassage()
          : passages.firstWhere(
              (p) => p.id == lastPassageId,
              orElse: repository.getFeaturedPassage,
            );
      final isResuming =
          lastPassageId != null && heroPassage.id == lastPassageId;
      final favorites = passages.where((passage) => passage.isFavorite).length;
      final completedCount = passages
          .where((p) => PracticeProgressStore.isCompleted(p.id))
          .length;
      final streak = PracticeProgressStore.currentStreak();
      final catalog = getIt<LessonCatalog>();

      return ShadowEditorialScaffold(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ShadowEditorialHeader(
              wordmark: 'Shadowing Practice',
              metadata: 'Luyện nói tiếng Anh theo nhịp',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Chọn cấp độ',
                    icon: const Icon(
                      Icons.tune_rounded,
                      color: ShadowColors.ink,
                    ),
                    onPressed: () => _openLevels(context),
                  ),
                  IconButton(
                    tooltip: 'Cài đặt & thông tin',
                    icon: const Icon(
                      Icons.info_outline_rounded,
                      color: ShadowColors.ink,
                    ),
                    onPressed: () => showAppInfoSheet(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShadowSpacing.lg,
                ShadowSpacing.lg,
                ShadowSpacing.lg,
                ShadowSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nói tự nhiên hơn mỗi ngày.',
                    style: ShadowType.displayLarge,
                  ),
                  const SizedBox(height: ShadowSpacing.sm),
                  const Text(
                    'Nghe giọng mẫu, bắt nhịp câu chữ và lặp lại những đoạn văn ngắn để luyện ngữ điệu mượt mà.',
                    style: ShadowType.body,
                  ),
                  const SizedBox(height: ShadowSpacing.xl),
                  _TodayPanel(
                    eyebrow: isResuming
                        ? 'Tiếp tục luyện gần nhất'
                        : 'Bài gợi ý hôm nay',
                    passage: heroPassage,
                    onOpenLibrary: () {
                      catalog.setLibraryFilters(
                        clearLevel: true,
                        favoritesOnly: false,
                      );
                      _switchTab(context, 1, const LibraryRoute());
                    },
                  ),
                  const SizedBox(height: ShadowSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _HomeStat(
                          label: 'Chuỗi ngày',
                          value: '$streak',
                          detail: streak > 0 ? 'Ngày liên tiếp' : 'Bắt đầu hôm nay',
                          onTap: () => context.router.push(
                            PacerPracticeRoute(passageId: heroPassage.id),
                          ),
                        ),
                      ),
                      const SizedBox(width: ShadowSpacing.sm),
                      Expanded(
                        child: _HomeStat(
                          label: 'Hoàn thành',
                          value: '$completedCount/${passages.length}',
                          detail: PracticeProgressStore.totalPracticeMinutes > 0
                              ? '${PracticeProgressStore.totalPracticeMinutes} phút luyện'
                              : 'Bài đã xong',
                          onTap: () {
                            catalog.setLibraryFilters(
                              clearLevel: true,
                              favoritesOnly: false,
                            );
                            _switchTab(context, 1, const LibraryRoute());
                          },
                        ),
                      ),
                      const SizedBox(width: ShadowSpacing.sm),
                      Expanded(
                        child: _HomeStat(
                          label: 'Đã lưu',
                          value: '$favorites',
                          detail: 'Yêu thích',
                          onTap: () {
                            catalog.setLibraryFilters(
                              clearLevel: true,
                              favoritesOnly: true,
                            );
                            _switchTab(context, 1, const LibraryRoute());
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ShadowSpacing.xl),
                  const ShadowMetadataLabel('Lộ trình luyện tập'),
                  const SizedBox(height: ShadowSpacing.md),
                  _PathTile(
                    index: '01',
                    title: 'Chọn cấp độ phù hợp',
                    body:
                        'Bắt đầu từ A2 nếu bạn muốn làm quen câu ngắn, nhịp nói chậm và dễ bắt theo.',
                    actionLabel: 'XEM CẤP ĐỘ',
                    onPressed: () => _openLevels(context),
                  ),
                  const SizedBox(height: ShadowSpacing.md),
                  _PathTile(
                    index: '02',
                    title: 'Chọn bài trong thư viện',
                    body:
                        'Lọc theo cấp độ hoặc chủ đề yêu thích, lưu lại các bài muốn lặp nhiều lần.',
                    actionLabel: 'MỞ THƯ VIỆN',
                    onPressed: () {
                      catalog.setLibraryFilters(
                        clearLevel: true,
                        favoritesOnly: false,
                      );
                      _switchTab(context, 1, const LibraryRoute());
                    },
                  ),
                  const SizedBox(height: ShadowSpacing.md),
                  _PathTile(
                    index: '03',
                    title: 'Luyện nói theo nhịp chuẩn',
                    body:
                        'Kết hợp nghe giọng mẫu từng câu rồi tăng dần tốc độ đọc theo WPM.',
                    actionLabel: 'BẮT ĐẦU LUYỆN',
                    onPressed: () => context.router.push(
                      PacerPracticeRoute(passageId: heroPassage.id),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _TodayPanel extends StatelessWidget {
  const _TodayPanel({
    required this.eyebrow,
    required this.passage,
    required this.onOpenLibrary,
  });

  final String eyebrow;
  final ShadowPassage passage;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    return ShadowPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShadowMetadataLabel(eyebrow),
          const SizedBox(height: ShadowSpacing.md),
          Text(passage.title, style: ShadowType.displayMedium),
          const SizedBox(height: ShadowSpacing.sm),
          Text(passage.description, style: ShadowType.body),
          const SizedBox(height: ShadowSpacing.lg),
          Wrap(
            spacing: ShadowSpacing.sm,
            runSpacing: ShadowSpacing.sm,
            children: [
              ShadowPill(label: passage.level.code, selected: true),
              ShadowPill(label: passage.topic.label),
              ShadowPill(label: _formatDuration(passage.duration)),
            ],
          ),
          const SizedBox(height: ShadowSpacing.lg),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ShadowCtaButton(
                  label: 'Bắt đầu luyện',
                  onPressed: () => context.router.push(
                    PacerPracticeRoute(passageId: passage.id),
                  ),
                ),
              ),
              const SizedBox(width: ShadowSpacing.sm),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: onOpenLibrary,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: ShadowColors.divider),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(ShadowRadius.sm),
                    ),
                  ),
                  child: Text(
                    'THƯ VIỆN',
                    style: ShadowType.metadata.copyWith(
                      color: ShadowColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeStat extends StatelessWidget {
  const _HomeStat({
    required this.label,
    required this.value,
    required this.detail,
    this.onTap,
  });

  final String label;
  final String value;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: const BorderRadius.all(ShadowRadius.md),
        onTap: onTap,
        child: ShadowPanel(
          padding: const EdgeInsets.all(ShadowSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShadowMetadataLabel(label),
              const SizedBox(height: ShadowSpacing.sm),
              Text(value, style: ShadowType.displayMedium),
              const SizedBox(height: ShadowSpacing.xs),
              Text(
                detail,
                style: ShadowType.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PathTile extends StatelessWidget {
  const _PathTile({
    required this.index,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onPressed,
  });

  final String index;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ShadowPanel(
      padding: const EdgeInsets.all(ShadowSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(index, style: ShadowType.metadata),
          const SizedBox(width: ShadowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ShadowType.title),
                const SizedBox(height: ShadowSpacing.xs),
                Text(body, style: ShadowType.caption),
                const SizedBox(height: ShadowSpacing.sm),
                TextButton(
                  onPressed: onPressed,
                  style: TextButton.styleFrom(
                    foregroundColor: ShadowColors.ink,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: ShadowType.metadata,
                  ),
                  child: Text(actionLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
