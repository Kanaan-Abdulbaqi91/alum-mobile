import 'package:json_annotation/json_annotation.dart';

part 'color_lookup.g.dart';

@JsonSerializable()
class ColorLookup {
  final String id;
  final String name;

  const ColorLookup({
    required this.id,
    required this.name,
  });

  factory ColorLookup.fromJson(Map<String, dynamic> json) => _$ColorLookupFromJson(json);
  Map<String, dynamic> toJson() => _$ColorLookupToJson(this);
}
