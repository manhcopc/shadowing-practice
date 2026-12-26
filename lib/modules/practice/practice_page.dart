import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/app/app_router.dart';
import '../../core/locators/di/getit_utils.dart';
import '../shadow_mvp/data/lesson_catalog.dart';
import '../shadow_mvp/presentation/catalog_view.dart';
import '../shadow_mvp/shadow_mvp.dart';

@RoutePage()
class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  void _openLibraryTab(BuildContext context, {bool favoritesOnly = false}) {
    getIt<LessonCatalog>().setLibraryFilters(
      clearLevel: true,
      favoritesOnly: favoritesOnly,
    );
    try {
      AutoTabsRouter.of(context).setActiveIndex(1);
    } catch (_) {
      context.router.push(const LibraryRoute());
    }
  }

  List<ShadowPassage> _onePerTopic(List<ShadowPassage> passages) {
    final seenTopics = <String>{};
    final result = <ShadowPassage>[];
    for (final passage in passages) {
      if (seenTopics.add(passage.topic.id)) {
        result.add(passage);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => CatalogView(
    builder: (repository) {
      final catalog = getIt<LessonCatalog>();
      final allPassages = repository.getPassages();
      final topicPicks = _onePerTopic(allPassages);
      final savedPassages = repository.getPassages(favoritesOnly: true);

      return ShadowEditorialScaffold(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const ShadowEditorialHeader(
              wordmark: 'Luyện tập',
              metadata: 'Bắt đầu nhanh & bài đã lưu',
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
                    'Không gian luyện nói',
                    style: ShadowType.displayMedium,
                  ),
                  const SizedBox(height: ShadowSpacing.sm),
                  const Text(
                    'Mở nhanh một bài tiêu biểu theo từng chủ đề hoặc luyện lại các bài bạn đã đánh dấu.',
                    style: ShadowType.body,
                  ),
                  const SizedBox(height: ShadowSpacing.xl),

                  // Quick drills: 1 representative passage per topic
                  const ShadowMetadataLabel('Luyện nhanh theo chủ đề'),
                  const SizedBox(height: ShadowSpacing.md),
                  for (final passage in topicPicks) ...[
                    _QuickDrillCard(passage: passage),
                    const SizedBox(height: ShadowSpacing.sm),
                  ],

                  const SizedBox(height: ShadowSpacing.xl),

                  // Saved passages directly playable
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShadowMetadataLabel(
                        'Bài đã lưu (${savedPassages.length})',
                      ),
                      if (savedPassages.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              _openLibraryTab(context, favoritesOnly: true),
                          style: TextButton.styleFrom(
                            foregroundColor: ShadowColors.ink,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'XEM TẤT CẢ',
                            style: ShadowType.metadata.copyWith(
                              color: ShadowColors.ink,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: ShadowSpacing.sm),
                  if (savedPassages.isEmpty)
                    ShadowPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chưa có bài đọc nào được lưu',
                            style: ShadowType.title.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: ShadowSpacing.xs),
                          const Text(
                            'Chạm biểu tượng đánh dấu trong thư viện để gom các bài muốn luyện lặp lại tại đây.',
                            style: ShadowType.caption,
                          ),
                          const SizedBox(height: ShadowSpacing.md),
                          OutlinedButton(
                            onPressed: () => _openLibraryTab(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: ShadowColors.ink),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(ShadowRadius.sm),
                              ),
                            ),
                            child: Text(
                              'KHÁM PHÁ THƯ VIỆN',
                              style: ShadowType.metadata.copyWith(
                                color: ShadowColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final passage in savedPassages) ...[
                      _SavedPassageCard(
                        passage: passage,
                        onRemove: () => catalog.favorite(passage.id),
                      ),
                      const SizedBox(height: ShadowSpacing.sm),
                    ],

                  const SizedBox(height: ShadowSpacing.xl),

                  // Compact 3-step shadowing guide
                  const ShadowMetadataLabel('Nhịp luyện 3 bước hiệu quả'),
                  const SizedBox(height: ShadowSpacing.sm),
                  ShadowPanel(
                    padding: const EdgeInsets.all(ShadowSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _TipRow(
                          step: '01',
                          text:
                              'Nghe toàn bài trước để cảm nhận tốc độ và ngữ điệu tổng thể.',
                        ),
                        SizedBox(height: ShadowSpacing.sm),
                        _TipRow(
                          step: '02',
                          text:
                              'Chuyển sang Nghe câu và đọc đuổi ngay sau giọng mẫu từng câu khó.',
                        ),
                        SizedBox(height: ShadowSpacing.sm),
                        _TipRow(
                          step: '03',
                          text:
                              'Tự đọc theo WPM và tăng dần +10 WPM khi đã trôi chảy.',
                        ),
                      ],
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

class _QuickDrillCard extends StatelessWidget {
  const _QuickDrillCard({required this.passage});

  final ShadowPassage passage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: const BorderRadius.all(ShadowRadius.md),
        onTap: () =>
            context.router.push(PacerPracticeRoute(passageId: passage.id)),
        child: ShadowPanel(
          padding: const EdgeInsets.all(ShadowSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: ShadowColors.ink,
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                          child: Text(
                            passage.level.code,
                            style: ShadowType.metadata.copyWith(
                              fontSize: 10,
                              color: ShadowColors.paper,
                            ),
                          ),
                        ),
                        const SizedBox(width: ShadowSpacing.sm),
                        Expanded(
                          child: Text(
                            passage.topic.label.toUpperCase(),
                            style: ShadowType.metadata.copyWith(fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ShadowSpacing.xs),
                    Text(
                      passage.title,
                      style: ShadowType.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      passage.sentences.first.text,
                      style: ShadowType.caption.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ShadowSpacing.sm),
              const Icon(
                Icons.play_circle_outline_rounded,
                color: ShadowColors.ink,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedPassageCard extends StatelessWidget {
  const _SavedPassageCard({required this.passage, required this.onRemove});

  final ShadowPassage passage;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: const BorderRadius.all(ShadowRadius.md),
        onTap: () =>
            context.router.push(PacerPracticeRoute(passageId: passage.id)),
        child: ShadowPanel(
          padding: const EdgeInsets.symmetric(
            horizontal: ShadowSpacing.md,
            vertical: ShadowSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passage.title,
                      style: ShadowType.title.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${passage.level.code} · ${passage.topic.label} · ${passage.sentences.length} câu',
                      style: ShadowType.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Bỏ lưu',
                visualDensity: VisualDensity.compact,
                onPressed: onRemove,
                icon: const Icon(
                  Icons.bookmark_rounded,
                  size: 20,
                  color: ShadowColors.ink,
                ),
              ),
              const Icon(
                Icons.play_arrow_rounded,
                size: 20,
                color: ShadowColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.step, required this.text});

  final String step;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step, style: ShadowType.metadata),
        const SizedBox(width: ShadowSpacing.sm),
        Expanded(child: Text(text, style: ShadowType.caption)),
      ],
    );
  }
}
