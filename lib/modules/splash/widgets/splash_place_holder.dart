import 'package:flutter/material.dart';

import '../../../common/constants/constants.dart';
import '../../../common/generated/assets.gen.dart';
import '../../shadow_mvp/design/shadow_design_tokens.dart';

class SplashPlaceHolder extends StatefulWidget {
  const SplashPlaceHolder({super.key});

  @override
  State<SplashPlaceHolder> createState() => _SplashPlaceHolderState();
}

class _SplashPlaceHolderState extends State<SplashPlaceHolder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadowColors.ivory,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(24)),
                child: Assets.images.logoApp.image(
                  height: 96,
                  width: 96,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: ShadowSpacing.lg),
              const Text(
                AppConstants.nameApp,
                style: ShadowType.displayMedium,
              ),
              const SizedBox(height: ShadowSpacing.xs),
              const Text(
                'LUYỆN NÓI TIẾNG ANH THEO NHỊP',
                style: ShadowType.metadata,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
