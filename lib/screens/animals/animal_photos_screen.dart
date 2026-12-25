// P-6.10 - Hayvan fotoğrafları yönetim ekranı

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/animal_photo.dart';
import '../../providers/animal_photo_provider.dart';
import '../../repositories/animal_photo_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animal_photo_gallery.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

enum _PhotoAction { view, primary, delete }

class AnimalPhotosScreen extends StatefulWidget {
  final String animalId;
  final String animalName;
  final String shelterId;

  final AnimalPhotoRepository repository;

  final ImagePicker? imagePicker;

  const AnimalPhotosScreen({
    super.key,
    required this.animalId,
    required this.animalName,
    required this.shelterId,
    required this.repository,
    this.imagePicker,
  });

  @override
  State<AnimalPhotosScreen> createState() => _AnimalPhotosScreenState();
}

class _AnimalPhotosScreenState extends State<AnimalPhotosScreen>
    with WidgetsBindingObserver {
  late final AnimalPhotoProvider _provider;

  late final ImagePicker _imagePicker;

  bool _isPicking = false;
  bool _allowPop = false;

  bool get _isBusy =>
      _isPicking || _provider.isProcessing || _provider.isLoading;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _imagePicker = widget.imagePicker ?? ImagePicker();

    _provider = AnimalPhotoProvider(
      widget.repository,
      animalId: widget.animalId,
      shelterId: widget.shelterId,
    );

    _provider.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isBusy && _provider.hasPhotos) {
      _provider.refreshPhotoUrls();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _provider.dispose();

    super.dispose();
  }

  void _closeScreen() {
    if (_provider.isProcessing || _isPicking || _allowPop) {
      return;
    }

    final changed = _provider.hasChanges;

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).pop(changed);
    });
  }

  // Kullanıcıya işlem sonucu gösterir.
  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Galeriden fotoğraf seçimi
  Future<void> _pickPhoto() async {
    if (_isBusy) return;

    setState(() {
      _isPicking = true;
    });

    try {
      final file = await _imagePicker.pickImage(source: ImageSource.gallery);

      if (!mounted || file == null) return;

      final size = await file.length();

      if (!mounted) return;

      if (size > AnimalPhotoRepository.maxFileSize) {
        _showMessage('Fotoğraf boyutu 5 MB değerini aşamaz.', isError: true);

        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      final selected = await _provider.selectPhoto(bytes);

      if (!mounted) return;

      if (!selected) {
        _showMessage(_provider.error ?? 'Fotoğraf seçilemedi.', isError: true);

        return;
      }

      final confirmed = await _showPreview();

      if (!mounted) return;

      if (confirmed != true) {
        _provider.clearSelectedPhoto();
        return;
      }

      await _uploadPhoto();
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Fotoğraf seçilemedi. Galeri erişimini kontrol ediniz.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  // Fotoğraf yükleme önizlemesi
  Future<bool?> _showPreview() async {
    final bytes = _provider.selectedPhoto;

    if (bytes == null) return false;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.sage,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Fotoğraf önizlemesi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ColoredBox(
                    color: AppColors.lightSage,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.contain,
                        semanticLabel: 'Seçilen fotoğraf',
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  '${widget.animalName} için seçilen '
                  'fotoğrafı yüklemek istiyor musunuz?',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                PrimaryButton(
                  text: 'Fotoğrafı Yükle',
                  onPressed: () {
                    Navigator.of(sheetContext).pop(true);
                  },
                ),

                const SizedBox(height: 12),

                SecondaryButton(
                  text: 'Vazgeç',
                  onPressed: () {
                    Navigator.of(sheetContext).pop(false);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Fotoğraf yükleme
  Future<void> _uploadPhoto() async {
    final success = await _provider.uploadPhoto();

    if (!mounted) return;

    if (success) {
      _showMessage('Fotoğraf başarıyla yüklendi.');
    } else {
      _showMessage(_provider.error ?? 'Fotoğraf yüklenemedi.', isError: true);
    }
  }

  // Tam ekran galeri
  Future<void> _openGallery(AnimalPhoto photo) async {
    final availablePhotos = _provider.photos.where((item) {
      final url = _provider.getPhotoUrl(item);

      return url != null && url.isNotEmpty;
    }).toList();

    final index = availablePhotos.indexWhere((item) => item.id == photo.id);

    if (index < 0) {
      _showMessage('Fotoğraf görüntülenemedi.', isError: true);

      await _provider.refreshPhotoUrls();

      return;
    }

    final urls = availablePhotos
        .map((item) => _provider.getPhotoUrl(item)!)
        .toList();

    await openAnimalPhotoGallery(context, imageUrls: urls, initialIndex: index);
  }

  // Ana fotoğraf seçimi
  Future<void> _setPrimaryPhoto(AnimalPhoto photo) async {
    if (_isBusy || photo.isPrimary) return;

    final success = await _provider.setPrimaryPhoto(photo.id);

    if (!mounted) return;

    if (success) {
      _showMessage('Ana fotoğraf güncellendi.');
    } else {
      _showMessage(
        _provider.error ?? 'Ana fotoğraf değiştirilemedi.',
        isError: true,
      );
    }
  }

  // Fotoğraf silme onayı
  Future<void> _deletePhoto(AnimalPhoto photo) async {
    if (_isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 40,
            color: AppColors.error,
          ),
          title: const Text('Fotoğrafı Sil'),
          content: const Text('Bu fotoğrafı silmek istediğinize emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Vazgeç'),
            ),

            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Sil',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final success = await _provider.deletePhoto(photo.id);

    if (!mounted) return;

    if (success) {
      _showMessage('Fotoğraf başarıyla silindi.');
    } else {
      _showMessage(_provider.error ?? 'Fotoğraf silinemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, child) {
        return PopScope<bool>(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _closeScreen();
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              centerTitle: true,
              leading: IconButton(
                tooltip: 'Geri',
                onPressed: _provider.isProcessing || _isPicking
                    ? null
                    : _closeScreen,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: const Text(
                'Hayvan Fotoğrafları',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            body: SafeArea(child: _buildBody()),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (!_provider.isInitialized && _provider.isLoading) {
      return const LoadingView(message: 'Fotoğraflar yükleniyor...');
    }

    if (!_provider.isInitialized && _provider.error != null) {
      return ErrorView(
        message: _provider.error!,
        onRetry: _provider.initialize,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _provider.loadPhotos,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            sliver: SliverToBoxAdapter(child: _buildHeader()),
          ),

          if (_provider.isUploading ||
              _provider.isLoading ||
              _provider.isValidating)
            const SliverToBoxAdapter(
              child: LinearProgressIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.lightSage,
              ),
            ),

          if (_provider.urlError != null || _provider.error != null)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              sliver: SliverToBoxAdapter(child: _buildErrorMessage()),
            ),

          if (_provider.hasPhotos)
            _buildPhotoGrid()
          else
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.photo_library_outlined,
                message:
                    'Henüz fotoğraf eklenmemiş.\n'
                    'İlk fotoğrafı galeriden seçebilirsiniz.',
              ),
            ),
        ],
      ),
    );
  }

  // Hayvanın ana fotoğrafını gösterir.
  Widget _buildAnimalAvatar() {
    final primaryPhoto = _provider.primaryPhoto;

    final imageUrl = primaryPhoto == null
        ? null
        : _provider.getPhotoUrl(primaryPhoto);

    const placeholder = Center(
      child: Icon(Icons.pets_rounded, color: AppColors.primary, size: 26),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 58,
        height: 58,
        color: AppColors.surface,
        child: imageUrl == null || imageUrl.isEmpty
            ? placeholder
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                semanticLabel: '${widget.animalName} ana fotoğrafı',
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return placeholder;
                },
              ),
      ),
    );
  }

  // Hayvan adı ve fotoğraf yükleme alanı
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightSage,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              _buildAnimalAvatar(),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.animalName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${_provider.photos.length} fotoğraf',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: _isBusy ? null : _pickPhoto,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(
            _provider.isUploading ? 'Yükleniyor...' : 'Fotoğraf Yükle',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightPink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'JPEG veya PNG formatında, en fazla '
                  '5 MB boyutunda fotoğraf yükleyebilirsiniz.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Fotoğraflar',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // Fotoğraf listesi
  Widget _buildPhotoGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final photo = _provider.photos[index];

          return _buildPhotoCard(photo);
        }, childCount: _provider.photos.length),
      ),
    );
  }

  // Kare fotoğraf kartı
  Widget _buildPhotoCard(AnimalPhoto photo) {
    final url = _provider.getPhotoUrl(photo);

    final processing =
        _provider.deletingPhotoId == photo.id ||
        _provider.changingPrimaryId == photo.id;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: _isBusy ? null : () => _openGallery(photo),
            child: url == null || url.isEmpty
                ? _buildPlaceholder()
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    semanticLabel: '${widget.animalName} fotoğrafı',
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder();
                    },
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;

                      return Container(
                        color: AppColors.lightSage,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
          ),

          if (photo.isPrimary)
            Positioned(
              left: 8,
              top: 8,
              right: 48,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Ana Fotoğraf',
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          Positioned(top: 6, right: 6, child: _buildPhotoMenu(photo)),

          if (processing)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.35),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.surface,
                  strokeWidth: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.lightSage,
      alignment: Alignment.center,
      child: const Icon(Icons.pets_rounded, size: 46, color: AppColors.primary),
    );
  }

  // Fotoğraf işlem menüsü
  Widget _buildPhotoMenu(AnimalPhoto photo) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<_PhotoAction>(
        tooltip: 'Fotoğraf işlemleri',
        enabled: !_isBusy,
        color: AppColors.surface,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.more_vert_rounded, color: AppColors.primary),
        iconSize: 22,
        onSelected: (action) {
          switch (action) {
            case _PhotoAction.view:
              _openGallery(photo);

            case _PhotoAction.primary:
              _setPrimaryPhoto(photo);

            case _PhotoAction.delete:
              _deletePhoto(photo);
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: _PhotoAction.view,
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, color: AppColors.primary),
                SizedBox(width: 12),
                Flexible(child: Text('Fotoğrafı Görüntüle')),
              ],
            ),
          ),

          if (!photo.isPrimary)
            const PopupMenuItem(
              value: _PhotoAction.primary,
              child: Row(
                children: [
                  Icon(Icons.star_outline_rounded, color: AppColors.primary),
                  SizedBox(width: 12),
                  Flexible(child: Text('Ana Fotoğraf Yap')),
                ],
              ),
            ),

          const PopupMenuItem(
            value: _PhotoAction.delete,
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, color: AppColors.error),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Fotoğrafı Sil',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightPink,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _provider.error ?? _provider.urlError ?? 'Fotoğraflar yüklenemedi.',
            style: const TextStyle(color: AppColors.error, fontSize: 14),
          ),

          TextButton.icon(
            onPressed: _isBusy ? null : _provider.loadPhotos,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }
}
