import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/locators/di/getit_utils.dart';
import '../shadow_mvp/data/lesson_catalog.dart';
import '../shadow_mvp/presentation/catalog_view.dart';
import '../shadow_mvp/shadow_mvp.dart';

@RoutePage()
class LevelPage extends StatelessWidget {
  const LevelPage({super.key});

  @override
  Widget build(BuildContext context) => CatalogView(
    builder: (repository) {
      final levels = repository.getLevels();
      final catalog = getIt<LessonCatalog>();

      return ShadowEditorialScaffold(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ShadowEditorialHeader(
              wordmark: 'Cấp độ',
              metadata: 'Chọn mức phù hợp với nhịp nói của bạn',
              trailing: IconButton(
                tooltip: 'Đóng',
                icon: const Icon(Icons.close_rounded, color: ShadowColors.ink),
                onPressed: () => Navigator.of(context).maybePop(),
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
                    'Bắt đầu từ tốc độ bạn thấy thoải mái.',
                    style: ShadowType.displayMedium,
                  ),
                  const SizedBox(height: ShadowSpacing.sm),
                  const Text(
                    'Chạm vào một cấp độ để mở danh sách bài tương ứng trong thư viện.',
                    style: ShadowType.body,
                  ),
                  const SizedBox(height: ShadowSpacing.xl),
                  for (final level in levels) ...[
                    _LevelTile(
                      level: level,
                      onTap: level.passageCount > 0
                          ? () {
                              catalog.setLibraryFilters(
                                level: level.level,
                                favoritesOnly: false,
                              );
                              Navigator.of(context).maybePop(level.level);
                            }
                          : null,
                    ),
                    const SizedBox(height: ShadowSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.level, this.onTap});

  final ShadowLevelOverview level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isLocked = level.passageCount == 0;

    return Opacity(
      opacity: isLocked ? 0.58 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: const BorderRadius.all(ShadowRadius.md),
          onTap: onTap,
          child: ShadowPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(level.level.code, style: ShadowType.displayMedium),
                    const SizedBox(width: ShadowSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _vietnameseTitle(level.level),
                            style: ShadowType.title,
                          ),
                          const SizedBox(height: ShadowSpacing.xs),
                          Text(
                            isLocked
                                ? 'Đang biên soạn bài đọc mới'
                                : '${level.passageCount} bài sẵn sàng',
                            style: ShadowType.caption,
                          ),
                        ],
                      ),
                    ),
                    if (level.isRecommended)
                      const ShadowPill(label: 'Đề xuất', selected: true)
                    else if (isLocked)
                      const ShadowPill(label: 'Sắp ra mắt'),
                  ],
                ),
                const SizedBox(height: ShadowSpacing.md),
                Text(_vietnameseDescription(level.level), style: ShadowType.body),
                if (level.topics.isNotEmpty) ...[
                  const SizedBox(height: ShadowSpacing.md),
                  Wrap(
                    spacing: ShadowSpacing.sm,
                    runSpacing: ShadowSpacing.sm,
                    children: level.topics
                        .map((topic) => ShadowPill(label: topic.label))
                        .toList(),
                  ),
                ],
                if (!isLocked) ...[
                  const SizedBox(height: ShadowSpacing.md),
                  Row(
                    children: [
                      Text(
                        'Mở danh sách bài ${level.level.code}',
                        style: ShadowType.metadata.copyWith(
                          color: ShadowColors.ink,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: ShadowColors.ink,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _vietnameseTitle(ShadowCefrLevel level) {
  return switch (level) {
    ShadowCefrLevel.a1 => 'Sơ cấp (Beginner)',
    ShadowCefrLevel.a2 => 'Sơ trung cấp (Elementary)',
    ShadowCefrLevel.b1 => 'Trung cấp (Intermediate)',
    ShadowCefrLevel.b2 => 'Trung cao cấp (Upper Intermediate)',
    ShadowCefrLevel.c1 => 'Cao cấp (Advanced)',
  };
}

String _vietnameseDescription(ShadowCefrLevel level) {
  return switch (level) {
    ShadowCefrLevel.a1 =>
      'Câu ngắn, từ vựng quen thuộc hằng ngày giúp làm quen khẩu hình.',
    ShadowCefrLevel.a2 =>
      'Đoạn kể ngắn về đời sống và thói quen, tốc độ vừa phải để bắt nhịp dễ dàng.',
    ShadowCefrLevel.b1 =>
      'Câu chuyện rõ mạch với nối âm, giảm âm và ngữ điệu kể chuyện tự nhiên.',
    ShadowCefrLevel.b2 =>
      'Ý diễn đạt dài hơn về công nghệ và quan điểm cá nhân, giữ nhịp ổn định.',
    ShadowCefrLevel.c1 =>
      'Sắc thái nâng cao và tốc độ nói gần với người bản xứ.',
  };
}
