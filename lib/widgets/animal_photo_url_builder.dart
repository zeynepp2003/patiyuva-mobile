// P-6.10 - Hayvan fotoğrafları için toplu imzalı URL yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../repositories/animal_photo_repository.dart';

class AnimalPhotoUrlBuilder extends StatefulWidget {
  final AnimalPhotoRepository? repository;
  final Iterable<String?> paths;
  final Widget Function(Map<String, String> urls) builder;

  const AnimalPhotoUrlBuilder({
    super.key,
    required this.repository,
    required this.paths,
    required this.builder,
  });

  @override
  State<AnimalPhotoUrlBuilder> createState() => _AnimalPhotoUrlBuilderState();
}

class _AnimalPhotoUrlBuilderState extends State<AnimalPhotoUrlBuilder> {
  Map<String, String> _urls = {};
  Set<String> _paths = {};

  Timer? _refreshTimer;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _updatePaths();
  }

  @override
  void didUpdateWidget(AnimalPhotoUrlBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.repository != widget.repository) {
      _urls = {};
      _updatePaths(force: true);
      return;
    }

    _updatePaths();
  }

  void _updatePaths({bool force = false}) {
    final paths = widget.paths
        .whereType<String>()
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toSet();

    if (!force && setEquals(paths, _paths)) return;

    _paths = paths;

    _urls = {
      for (final entry in _urls.entries)
        if (paths.contains(entry.key)) entry.key: entry.value,
    };

    _loadUrls();
  }

  Future<void> _loadUrls() async {
    final requestId = ++_requestId;
    final repository = widget.repository;

    _refreshTimer?.cancel();

    if (repository == null || _paths.isEmpty) {
      return;
    }

    final paths = Set<String>.of(_paths);

    try {
      final urls = await repository.getPhotoUrls(paths);

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _urls = urls;
      });

      _refreshTimer = Timer(
        urls.length < paths.length
            ? const Duration(minutes: 1)
            : const Duration(minutes: 55),
        _loadUrls,
      );
    } catch (_) {
      if (!mounted || requestId != _requestId) return;

      _refreshTimer = Timer(const Duration(minutes: 1), _loadUrls);
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _requestId++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(_urls);
  }
}
