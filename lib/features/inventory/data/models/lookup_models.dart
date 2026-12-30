import 'package:json_annotation/json_annotation.dart';

part 'lookup_models.g.dart';

@JsonSerializable()
class LookupModel {
  final String id;
  final String name;

  LookupModel({required this.id, required this.name});

  factory LookupModel.fromJson(Map<String, dynamic> json) => _$LookupModelFromJson(json);
  Map<String, dynamic> toJson() => _$LookupModelToJson(this);
}

@JsonSerializable()
class LocationModel extends LookupModel {
  LocationModel({required super.id, required super.name});
  factory LocationModel.fromJson(Map<String, dynamic> json) => _$LocationModelFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$LocationModelToJson(this);
}

@JsonSerializable()
class SystemModel extends LookupModel {
  SystemModel({required super.id, required super.name});
  factory SystemModel.fromJson(Map<String, dynamic> json) => _$SystemModelFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$SystemModelToJson(this);
}

@JsonSerializable()
class ColorModel extends LookupModel {
  ColorModel({required super.id, required super.name});
  factory ColorModel.fromJson(Map<String, dynamic> json) => _$ColorModelFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$ColorModelToJson(this);
}

@JsonSerializable()
class GroupModel extends LookupModel {
  @JsonKey(name: 'unit_of_measurement')
  final String? unitOfMeasurement;
  final int? count;

  GroupModel({
    required super.id,
    required super.name,
    this.unitOfMeasurement,
    this.count,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) => _$GroupModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$GroupModelToJson(this);
}

@JsonSerializable()
class CompanyModel extends LookupModel {
  final String? code;

  CompanyModel({
    required super.id,
    required super.name,
    this.code,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) => _$CompanyModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$CompanyModelToJson(this);
}
