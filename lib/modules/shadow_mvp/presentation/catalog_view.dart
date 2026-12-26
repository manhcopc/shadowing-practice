import 'package:flutter/material.dart';
import '../../../core/locators/di/getit_utils.dart';
import '../data/lesson_catalog.dart';
import '../data/shadow_passage_repository.dart';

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
                  ? 'Missing SHADOW_API_KEY.\nRun with --dart-define-from-file=.dart_tool/shadow-local.json'
                  : 'Could not load lessons.',
              retry: catalog.retry,
            );
          }
          if (!state.hasData) return const LessonStatus();
          if (state.data!.getPassages().isEmpty) {
            return LessonStatus(
              message: 'No published lessons yet.',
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
    appBar: Navigator.canPop(context) ? AppBar() : null,
    body: Center(
      child: message == null
          ? const CircularProgressIndicator()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message!),
                if (retry != null)
                  TextButton(onPressed: retry, child: const Text('Retry')),
              ],
            ),
    ),
  );
}
