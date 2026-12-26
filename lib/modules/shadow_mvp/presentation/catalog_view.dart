import 'package:flutter/material.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../data/lesson_catalog.dart';
import '../data/shadow_passage_repository.dart';
import '../design/shadow_design_tokens.dart';
import '../design/shadow_editorial_widgets.dart';

class CatalogView extends StatelessWidget {
  const CatalogView({super.key, required this.builder});
  final Widget Function(ShadowPassageRepository) builder;

  @override
  Widget build(BuildContext context) {
    final catalog = getIt<LessonCatalog>();
    return ListenableBuilder(
      listenable: catalog,
      builder: (_, _) => FutureBuilder<ShadowPassageRepository>(
        future: catalog.load(),
        builder: (_, state) {
          if (state.hasError) {
            return LessonStatus(
              message: !catalog.isConfigured
                  ? 'Chưa cấu hình SHADOW_API_KEY.\nKiểm tra file .env hoặc .dart_tool/shadow-local.json.'
                  : 'Không thể tải danh sách bài học.\nVui lòng kiểm tra kết nối mạng và thử lại.',
              retry: catalog.retry,
            );
          }
          if (!state.hasData) return const LessonStatus();
          if (state.data!.getPassages().isEmpty) {
            return LessonStatus(
              message: 'Chưa có bài học nào được xuất bản.',
              retry: catalog.retry,
            );
          }
          return builder(state.data!);
        },
      ),
    );
  }
}

class LessonStatus extends StatelessWidget {
  const LessonStatus({super.key, this.message, this.retry});
  final String? message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ShadowColors.ivory,
    appBar: Navigator.canPop(context)
        ? AppBar(
            backgroundColor: ShadowColors.ivory,
            foregroundColor: ShadowColors.ink,
            elevation: 0,
          )
        : null,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(ShadowSpacing.xl),
        child: message == null
            ? const CircularProgressIndicator(
                strokeWidth: 2,
                color: ShadowColors.ink,
              )
            : ShadowPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message!,
                      style: ShadowType.body,
                      textAlign: TextAlign.center,
                    ),
                    if (retry != null) ...[
                      const SizedBox(height: ShadowSpacing.lg),
                      ShadowCtaButton(label: 'Thử lại', onPressed: retry),
                    ],
                  ],
                ),
              ),
      ),
    ),
  );
}
