// P-6.1 - Hayvan listeleme ve sayfalama sonuçları

import 'animal_card_data.dart';

class AnimalPageResult {
  final List<AnimalCardData> items;
  final int totalCount;
  final int page;
  final int pageSize;

  AnimalPageResult({
    required Iterable<AnimalCardData> items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  }) : items = List.unmodifiable(items);

  bool get hasMore => page * pageSize < totalCount;
}
