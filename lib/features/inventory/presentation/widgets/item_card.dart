import 'package:flutter/material.dart';
import '../../data/models/item_model.dart';
import 'inventory_card.dart';

export 'inventory_card.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onImageTap;

  const ItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return InventoryCard(
      item: item,
      onEdit: onEdit,
      onDelete: onDelete,
      onImageTap: onImageTap,
      onQuickTransfer: () {},
      onMoveBin: () {},
      onAdjustStock: () {},
      onInspectQASpecs: () {},
    );
  }
}
