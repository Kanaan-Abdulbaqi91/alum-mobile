// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lookup_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LookupModel _$LookupModelFromJson(Map<String, dynamic> json) =>
    LookupModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$LookupModelToJson(LookupModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

LocationModel _$LocationModelFromJson(Map<String, dynamic> json) =>
    LocationModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$LocationModelToJson(LocationModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

SystemModel _$SystemModelFromJson(Map<String, dynamic> json) =>
    SystemModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$SystemModelToJson(SystemModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

ColorModel _$ColorModelFromJson(Map<String, dynamic> json) =>
    ColorModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$ColorModelToJson(ColorModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

GroupModel _$GroupModelFromJson(Map<String, dynamic> json) => GroupModel(
  id: json['id'] as String,
  name: json['name'] as String,
  unitOfMeasurement: json['unit_of_measurement'] as String?,
  count: (json['count'] as num?)?.toInt(),
);

Map<String, dynamic> _$GroupModelToJson(GroupModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'unit_of_measurement': instance.unitOfMeasurement,
      'count': instance.count,
    };

CompanyModel _$CompanyModelFromJson(Map<String, dynamic> json) => CompanyModel(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String?,
);

Map<String, dynamic> _$CompanyModelToJson(CompanyModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
    };
