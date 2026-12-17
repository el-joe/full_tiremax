// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tire_spec.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TireSpec _$TireSpecFromJson(Map<String, dynamic> json) => _TireSpec(
  width: json['width'] as num? ?? 0,
  aspect_ratio: json['aspect_ratio'] as num? ?? 0,
  rim_diameter: json['rim_diameter'] as num? ?? 0,
  load_index: json['load_index'] as String? ?? '',
  speed_rating: json['speed_rating'] as String? ?? '',
  usage_type: json['usage_type'] as String? ?? '',
  runflat: json['runflat'] as bool? ?? false,
  size_string: json['size_string'] as String? ?? '',
  noise_db: (json['noise_db'] as num?)?.toInt(),
  weight_kg: json['weight_kg'] as num?,
);

Map<String, dynamic> _$TireSpecToJson(_TireSpec instance) => <String, dynamic>{
  'width': instance.width,
  'aspect_ratio': instance.aspect_ratio,
  'rim_diameter': instance.rim_diameter,
  'load_index': instance.load_index,
  'speed_rating': instance.speed_rating,
  'usage_type': instance.usage_type,
  'runflat': instance.runflat,
  'size_string': instance.size_string,
  'noise_db': instance.noise_db,
  'weight_kg': instance.weight_kg,
};
