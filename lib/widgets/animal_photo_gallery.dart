// P-6.7 - Hayvan fotoğraf galerisi

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// P-6.10 - Ortak tam ekran fotoğraf galerisi

Future<int?> openAnimalPhotoGallery(
  BuildContext context, {
  required List<String> imageUrls,
  required int initialIndex,
}) async {
  if (imageUrls.isEmpty ||
      initialIndex < 0 ||
      initialIndex >= imageUrls.length) {
    return null;
  }

  return Navigator.of(context).push<int>(
    MaterialPageRoute<int>(
      builder: (context) {
        return _FullScreenAnimalGallery(
          imageUrls: List<String>.of(imageUrls),
          initialIndex: initialIndex,
        );
      },
    ),
  );
}

class AnimalPhotoGallery extends StatefulWidget {
  final List<String> imageUrls;
  final VoidCallback onBack;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;
  final bool isFavoriteLoading;

  const AnimalPhotoGallery({
    super.key,
    required this.imageUrls,
    required this.onBack,
    this.onFavoriteTap,
    this.isFavorite = false,
    this.isFavoriteLoading = false,
  });

  @override
  State<AnimalPhotoGallery> createState() => _AnimalPhotoGalleryState();
}

class _AnimalPhotoGalleryState extends State<AnimalPhotoGallery> {
  final PageController _pageController = PageController();

  int _currentIndex = 0;

  @override
  void didUpdateWidget(covariant AnimalPhotoGallery oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldUrls = oldWidget.imageUrls;
    final newUrls = widget.imageUrls;

    bool changed = oldUrls.length != newUrls.length;

    if (!changed) {
      for (int i = 0; i < newUrls.length; i++) {
        if (oldUrls[i] != newUrls[i]) {
          changed = true;
          break;
        }
      }
    }

    if (changed) {
      _currentIndex = 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  // Tam ekran fotoğraf görüntüleme

  Future<void> _openFullScreen(int index) async {
    final urls = List<String>.of(widget.imageUrls);

    if (urls.isEmpty) return;

    final selectedIndex = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) {
          return _FullScreenAnimalGallery(imageUrls: urls, initialIndex: index);
        },
      ),
    );

    if (!mounted) return;

    if (selectedIndex == null) return;

    if (selectedIndex >= widget.imageUrls.length) return;

    if (_pageController.hasClients) {
      _pageController.jumpToPage(selectedIndex);
    }
  }

  // Fotoğraf sayfa göstergeleri

  Widget _buildIndicators() {
    if (widget.imageUrls.length <= 1) {
      return const SizedBox.shrink();
    }

    return Semantics(
      label: '${_currentIndex + 1} / ${widget.imageUrls.length} fotoğraf',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.imageUrls.length, (index) {
            final selected = _currentIndex == index;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: selected ? 10 : 7,
              height: selected ? 10 : 7,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.5),
              ),
            );
          }),
        ),
      ),
    );
  }

  // Geri dönüş butonu

  Widget _buildBackButton() {
    return _GalleryActionButton(
      tooltip: 'Geri dön',
      onPressed: widget.onBack,
      child: const Icon(
        Icons.arrow_back_rounded,
        size: 24,
        color: AppColors.primary,
      ),
    );
  }

  // Favori butonu

  Widget _buildFavoriteButton() {
    return _GalleryActionButton(
      tooltip: widget.isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
      onPressed: widget.isFavoriteLoading ? null : widget.onFavoriteTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: widget.isFavoriteLoading
            ? const SizedBox(
                key: ValueKey('favorite-loading'),
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              )
            : Icon(
                widget.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(widget.isFavorite),
                size: 26,
                color: widget.isFavorite
                    ? AppColors.favorite
                    : AppColors.primary,
              ),
      ),
    );
  }

  Widget _buildGallery() {
    if (widget.imageUrls.isEmpty) {
      return const _PhotoPlaceholder();
    }

    return PageView.builder(
      controller: _pageController,
      itemCount: widget.imageUrls.length,
      onPageChanged: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      itemBuilder: (context, index) {
        return _AnimalNetworkPhoto(
          imageUrl: widget.imageUrls[index],
          fit: BoxFit.cover,
          semanticLabel: 'Hayvan fotoğrafı ${index + 1}',
          onTap: () => _openFullScreen(index),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.35;

    final safeTop = MediaQuery.paddingOf(context).top;

    final galleryHeight = height
        .clamp(safeTop + 140, double.infinity)
        .toDouble();

    return SizedBox(
      width: double.infinity,
      height: galleryHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildGallery(),

          // Üst bölümde hafif gölgelendirme
          if (widget.imageUrls.isNotEmpty)
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.16),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.12),
                    ],
                    stops: const [0, 0.30, 0.75, 1],
                  ),
                ),
              ),
            ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_buildBackButton(), _buildFavoriteButton()],
                ),
              ),
            ),
          ),

          if (widget.imageUrls.length > 1)
            Positioned(
              bottom: 32,
              left: 16,
              right: 16,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildIndicators(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Galeri üzerinde kullanılan dairesel işlem butonu

class _GalleryActionButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;
  final Widget child;

  const _GalleryActionButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(tooltip: tooltip, onPressed: onPressed, icon: child),
      ),
    );
  }
}

// Ağ üzerinden fotoğraf yükleme

class _AnimalNetworkPhoto extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _AnimalNetworkPhoto({
    required this.imageUrl,
    required this.fit,
    required this.semanticLabel,
    this.onTap,
  });

  bool get _isValidUrl {
    final uri = Uri.tryParse(imageUrl.trim());

    if (uri == null) return false;

    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return false;
    }

    return uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isValidUrl) {
      return const _PhotoPlaceholder();
    }

    return Image.network(
      imageUrl.trim(),
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      semanticLabel: semanticLabel,
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == null && !wasSynchronouslyLoaded) {
          return const ColoredBox(
            color: AppColors.lightSage,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
            ),
          );
        }

        if (onTap == null) {
          return child;
        }

        return Semantics(
          button: true,
          label: 'Fotoğrafı tam ekran aç',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: child,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const _PhotoPlaceholder();
      },
    );
  }
}

// Fotoğraf bulunmadığında gösterilecek görünüm

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Hayvan fotoğrafı bulunmuyor',
      child: ExcludeSemantics(
        child: ColoredBox(
          color: AppColors.lightSage,
          child: Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface.withValues(alpha: 0.65),
              ),
              child: const Icon(
                Icons.pets_rounded,
                size: 62,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Tam ekran fotoğraf galerisi

class _FullScreenAnimalGallery extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const _FullScreenAnimalGallery({
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<_FullScreenAnimalGallery> createState() =>
      _FullScreenAnimalGalleryState();
}

class _FullScreenAnimalGalleryState extends State<_FullScreenAnimalGallery> {
  late final PageController _pageController;

  late int _currentIndex;

  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  void _closeGallery() {
    Navigator.pop(context, _currentIndex);
  }

  void _handleZoomChanged(bool zoomed) {
    if (!mounted) return;

    if (_isZoomed == zoomed) return;

    setState(() {
      _isZoomed = zoomed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            physics: _isZoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                _isZoomed = false;
              });
            },
            itemBuilder: (context, index) {
              return _ZoomableAnimalPhoto(
                key: ValueKey(index),
                imageUrl: widget.imageUrls[index],
                semanticLabel: 'Hayvan fotoğrafı ${index + 1}',
                onZoomChanged: (zoomed) {
                  if (index == _currentIndex) {
                    _handleZoomChanged(zoomed);
                  }
                },
              );
            },
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Galeriyi kapat',
                      onPressed: _closeGallery,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    const Spacer(),

                    if (widget.imageUrls.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentIndex + 1} / '
                          '${widget.imageUrls.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Yakınlaştırılabilir fotoğraf bileşeni

class _ZoomableAnimalPhoto extends StatefulWidget {
  final String imageUrl;
  final String semanticLabel;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableAnimalPhoto({
    super.key,
    required this.imageUrl,
    required this.semanticLabel,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableAnimalPhoto> createState() => _ZoomableAnimalPhotoState();
}

class _ZoomableAnimalPhotoState extends State<_ZoomableAnimalPhoto> {
  final TransformationController _controller = TransformationController();

  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();

    _controller.addListener(_handleTransformation);
  }

  void _handleTransformation() {
    final scale = _controller.value.getMaxScaleOnAxis();

    final zoomed = scale > 1.01;

    if (_isZoomed == zoomed) return;

    _isZoomed = zoomed;

    widget.onZoomChanged(zoomed);
  }

  void _resetZoom() {
    _controller.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTransformation);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _resetZoom,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 1,
        maxScale: 4,
        panEnabled: _isZoomed,
        onInteractionEnd: (_) {
          if (!mounted) return;

          setState(() {});
        },
        child: _AnimalNetworkPhoto(
          imageUrl: widget.imageUrl,
          fit: BoxFit.contain,
          semanticLabel: widget.semanticLabel,
        ),
      ),
    );
  }
}
