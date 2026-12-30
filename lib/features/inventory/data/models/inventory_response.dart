import 'package:json_annotation/json_annotation.dart';
import 'item_model.dart';

part 'inventory_response.g.dart';

@JsonSerializable()
class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) => _$PaginationMetaFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationMetaToJson(this);
}

class InventorySummary {
  final int totalItems;
  final int totalQuantity;
  final int lowStockCount;

  const InventorySummary({
    this.totalItems = 0,
    this.totalQuantity = 0,
    this.lowStockCount = 0,
  });

  factory InventorySummary.fromJson(Map<String, dynamic> json) {
    return InventorySummary(
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['totalQuantity'] as num?)?.toInt() ?? 0,
      lowStockCount: (json['lowStockCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalItems': totalItems,
        'totalQuantity': totalQuantity,
        'lowStockCount': lowStockCount,
      };
}

@JsonSerializable()
class InventoryResponse {
  final List<ItemModel> items;
  final PaginationMeta pagination;
  final InventorySummary? summary;

  InventoryResponse({
    required this.items,
    required this.pagination,
    this.summary,
  });

  factory InventoryResponse.fromJson(Map<String, dynamic> json) => _$InventoryResponseFromJson(json);
  Map<String, dynamic> toJson() => _$InventoryResponseToJson(this);
}
