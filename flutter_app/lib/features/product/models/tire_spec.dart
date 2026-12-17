import 'package:freezed_annotation/freezed_annotation.dart';

part 'tire_spec.freezed.dart';
part 'tire_spec.g.dart';

/// Mirrors `frontend/types/product.type.ts` (`TireSpec`).
@freezed
abstract class TireSpec with _$TireSpec {
  const factory TireSpec({
    @Default(0) num width,
    @Default(0) num aspect_ratio,
    @Default(0) num rim_diameter,
    @Default('') String load_index,
    @Default('') String speed_rating,
    @Default('') String usage_type,
    @Default(false) bool runflat,
    @Default('') String size_string,
    int? noise_db,
    num? weight_kg,
  }) = _TireSpec;

  factory TireSpec.fromJson(Map<String, dynamic> json) =>
      _$TireSpecFromJson(json);
}
