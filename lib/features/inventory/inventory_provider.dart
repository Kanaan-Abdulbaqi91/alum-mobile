import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/inventory_item.dart';
import '../../data/repositories/inventory_repository.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String query) => state = query;
}

final inventorySearchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

final inventoryListProvider = FutureProvider<List<InventoryItem>>((ref) async {
  final repo = ref.watch(inventoryRepositoryProvider);
  final query = ref.watch(inventorySearchQueryProvider);
  
  if (query.isNotEmpty) {
    return repo.searchItems(query);
  }
  return repo.getItems();
});
