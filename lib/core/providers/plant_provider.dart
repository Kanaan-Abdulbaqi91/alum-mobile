import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Representation of an operating facility / manufacturing plant in AlBar.
class PlantState {
  final String id;
  final String name;
  final String description;

  const PlantState({
    required this.id,
    required this.name,
    required this.description,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlantState &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}

/// Standard factory plant directory for AlBar Industrial Aluminum manufacturing.
const List<PlantState> defaultOperatingPlants = [
  PlantState(
    id: 'plant-04',
    name: 'Plant 04 · Riyadh Industrial',
    description: 'Heavy Billet Extrusion & Smelter Yard',
  ),
  PlantState(
    id: 'plant-01',
    name: 'PLANT 01 • AL-BAR',
    description: 'Main Extrusion Plant • Jubail 2',
  ),
  PlantState(
    id: 'plant-02',
    name: 'PLANT 02 • AL-BAR',
    description: 'Powder Coating & Anodizing Line • Dammam',
  ),
];

/// Global Notifier managing the active manufacturing plant across the user session.
class PlantNotifier extends Notifier<PlantState> {
  @override
  PlantState build() {
    return defaultOperatingPlants.first;
  }

  void selectPlant(PlantState plant) {
    state = plant;
  }

  void selectPlantByName(String name) {
    final match = defaultOperatingPlants.firstWhere(
      (p) => p.name == name || p.id == name,
      orElse: () => PlantState(
        id: 'custom',
        name: name,
        description: 'Industrial Facility',
      ),
    );
    state = match;
  }
}

/// Global provider for the currently selected manufacturing plant.
final plantProvider =
    NotifierProvider<PlantNotifier, PlantState>(PlantNotifier.new);
