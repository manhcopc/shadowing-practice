import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/app/app_router.dart';
import '../../core/locators/di/getit_utils.dart';
import '../shadow_mvp/data/lesson_catalog.dart';
import '../shadow_mvp/data/practice_progress_store.dart';
import '../shadow_mvp/presentation/catalog_view.dart';
import '../shadow_mvp/shadow_mvp.dart';

@RoutePage()
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _searchController = TextEditingController();
  ShadowPassageTopic? _topic;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CatalogView(
    builder: (repository) {
      final catalog = getIt<LessonCatalog>();
      final selectedLevel = catalog.libraryLevelFilter;
      final favoritesOnly = catalog.libraryFavoritesOnly;

      final filtered = repository
          .getPassages(
            level: selectedLevel,
            topic: _topic,
            favoritesOnly: favoritesOnly,
          )
          .where((passage) {
            final q = _query.trim().toLowerCase();
            if (q.isEmpty) return true;
            return passage.title.toLowerCase().contains(q) ||
                passage.description.toLowerCase().contains(q) ||
                passage.topic.label.toLowerCase().contains(q);
          })
          .toList();

      final hasActiveFilters =
          selectedLevel != null ||
          _topic != null ||
          favoritesOnly ||
          _query.trim().isNotEmpty;

      return ShadowEditorialScaffold(
        child: RefreshIndicator(
          color: ShadowColors.ink,
          backgroundColor: ShadowColors.paper,
          onRefresh: () async {
            await catalog.refresh();
          },
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const ShadowEditorialHeader(
                wordmark: 'Thư viện',
                metadata: 'Chọn bài đọc theo cấp độ & chủ đề',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShadowSpacing.lg,
                  ShadowSpacing.md,
                  ShadowSpacing.lg,
                  ShadowSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Editorial search input
                    Container(
                      decoration: BoxDecoration(
                        color: ShadowColors.paper,
                        border: Border.all(color: ShadowColors.divider),
                        borderRadius: const BorderRadius.all(ShadowRadius.sm),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        style: ShadowType.body.copyWith(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Tìm bài theo tiêu đề hoặc chủ đề...',
                          hintStyle: ShadowType.caption.copyWith(fontSize: 13),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: ShadowColors.muted,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Xóa tìm kiếm',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: ShadowColors.muted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: ShadowSpacing.md,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: ShadowSpacing.md),

                    // Level filters (single compact row)
                    const ShadowMetadataLabel('Cấp độ'),
                    const SizedBox(height: ShadowSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ShadowPill(
                            label: 'Tất cả',
                            selected: selectedLevel == null,
                            onTap: () =>
                                catalog.setLibraryFilters(clearLevel: true),
                          ),
                          for (final level in ShadowCefrLevel.values) ...[
                            const SizedBox(width: ShadowSpacing.xs),
                            ShadowPill(
                              label: level.code,
                              selected: selectedLevel == level,
                              onTap: () =>
                                  catalog.setLibraryFilters(level: level),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: ShadowSpacing.md),

                    // Topic filters (single compact row)
                    const ShadowMetadataLabel('Chủ đề'),
                    const SizedBox(height: ShadowSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ShadowPill(
                            label: 'Tất cả',
                            selected: _topic == null,
                            onTap: () => setState(() => _topic = null),
                          ),
                          for (final topic in repository.topics) ...[
                            const SizedBox(width: ShadowSpacing.xs),
                            ShadowPill(
                              label: topic.label,
                              selected: _topic == topic,
                              onTap: () => setState(() => _topic = topic),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: ShadowSpacing.md),

                    // Saved toggle + result counter + reset
                    Row(
                      children: [
                        ShadowPill(
                          label: favoritesOnly ? 'Chỉ bài đã lưu' : 'Đã lưu',
                          selected: favoritesOnly,
                          onTap: () => catalog.setLibraryFilters(
                            favoritesOnly: !favoritesOnly,
                          ),
                        ),
                        if (hasActiveFilters) ...[
                          const SizedBox(width: ShadowSpacing.sm),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _topic = null;
                                _query = '';
                              });
                              catalog.setLibraryFilters(
                                clearLevel: true,
                                favoritesOnly: false,
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: ShadowColors.muted,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ShadowSpacing.xs,
                              ),
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Xóa lọc',
                              style: ShadowType.caption.copyWith(
                                color: ShadowColors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          '${filtered.length} bài',
                          style: ShadowType.metadata,
                        ),
                      ],
                    ),
                    const SizedBox(height: ShadowSpacing.md),

                    if (filtered.isEmpty)
                      const _EmptyLibraryState()
                    else
                      for (final entry in filtered.indexed) ...[
                        _PassageTile(
                          index: entry.$1 + 1,
                          passage: entry.$2,
                          completedCount: PracticeProgressStore.completedCountFor(
                            entry.$2.id,
                          ),
                          onFavorite: () async {
                            await catalog.favorite(entry.$2.id);
                          },
                        ),
                        const SizedBox(height: ShadowSpacing.sm),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _PassageTile extends StatelessWidget {
  const _PassageTile({
    required this.index,
    required this.passage,
    required this.completedCount,
    required this.onFavorite,
  });

  final int index;
  final ShadowPassage passage;
  final int completedCount;
  final VoidCallback onFavorite;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      index.toString().padLeft(2, '0'),
                      style: ShadowType.metadata,
                    ),
                  ),
                  const SizedBox(width: ShadowSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          passage.title,
                          style: ShadowType.title.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          passage.description,
                          style: ShadowType.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: passage.isFavorite ? 'Bỏ lưu bài' : 'Lưu bài đọc',
                    visualDensity: VisualDensity.compact,
                    onPressed: onFavorite,
                    icon: Icon(
                      passage.isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: ShadowColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ShadowSpacing.sm),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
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
                      '${passage.topic.label} · ${_formatDuration(passage.duration)} · ${passage.sentences.length} câu',
                      style: ShadowType.caption.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (completedCount > 0) ...[
                    const SizedBox(width: ShadowSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ShadowColors.success.withValues(alpha: 0.12),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(5),
                        ),
                      ),
                      child: Text(
                        completedCount > 1
                            ? 'Đã luyện ×$completedCount'
                            : 'Đã luyện',
                        style: ShadowType.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: ShadowColors.success,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: ShadowSpacing.xs),
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: ShadowColors.ink,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState();

  @override
  Widget build(BuildContext context) {
    return const ShadowPanel(
      child: Text(
        'Không tìm thấy bài đọc phù hợp với bộ lọc hiện tại.',
        style: ShadowType.body,
      ),
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
