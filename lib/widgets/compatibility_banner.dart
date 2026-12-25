// P-6.5 - Hayvan uyumluluk testi tanıtım kartı

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class CompatibilityBanner extends StatelessWidget {
  final VoidCallback? onStartTest;
  final String? illustrationAsset;

  const CompatibilityBanner({
    super.key,
    this.onStartTest,
    this.illustrationAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 150),
      decoration: BoxDecoration(
        color: AppColors.lightPink,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 310;

          final textScale = MediaQuery.textScalerOf(context).scale(1);

          final showVerticalLayout = isCompact || textScale > 1.3;

          return Stack(
            children: [
              Positioned(
                top: -35,
                right: -25,
                child: _buildDecorationCircle(145),
              ),
              Positioned(
                bottom: -45,
                right: 45,
                child: _buildDecorationCircle(100),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: showVerticalLayout
                    ? _buildVerticalLayout()
                    : _buildHorizontalLayout(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDecorationCircle(double size) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.secondary.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _buildHorizontalLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 65, child: _buildContent()),
        const SizedBox(width: 8),
        Expanded(flex: 35, child: _buildIllustration()),
      ],
    );
  }

  Widget _buildVerticalLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildContent(),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(width: 110, child: _buildIllustration()),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sana uygun dostu bul',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Yaşam tarzına en uygun dostunu keşfet.',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        _buildStartButton(),
      ],
    );
  }

  Widget _buildStartButton() {
    return FilledButton(
      onPressed: onStartTest,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.65),
        disabledForegroundColor: AppColors.surface,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              'Uyum testine başla',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 6),
          Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    final asset = illustrationAsset?.trim();

    if (asset == null || asset.isEmpty) {
      return _buildDecorativePaws();
    }

    return ExcludeSemantics(
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildDecorativePaws();
        },
      ),
    );
  }

  Widget _buildDecorativePaws() {
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.maxWidth;

            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: size * 0.80,
                  height: size * 0.80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface.withValues(alpha: 0.55),
                  ),
                ),
                Transform.rotate(
                  angle: -0.22,
                  child: Icon(
                    Icons.pets_rounded,
                    size: size * 0.55,
                    color: AppColors.primary,
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Transform.rotate(
                    angle: 0.35,
                    child: Icon(
                      Icons.pets_rounded,
                      size: size * 0.22,
                      color: AppColors.favorite.withValues(alpha: 0.65),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Transform.rotate(
                    angle: -0.4,
                    child: Icon(
                      Icons.pets_rounded,
                      size: size * 0.19,
                      color: AppColors.primary.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
