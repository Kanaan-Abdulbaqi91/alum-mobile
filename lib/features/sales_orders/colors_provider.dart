import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/color_lookup.dart';
import '../../data/repositories/lookup_repository.dart';

/// Cached provider for fetching colors from the lookups API.
/// Data is fetched once and cached for the lifetime of the provider.
final colorsProvider = FutureProvider<List<ColorLookup>>((ref) async {
  final repo = ref.read(lookupRepositoryProvider);
  return repo.getColors();
});
