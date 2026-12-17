import 'package:freezed_annotation/freezed_annotation.dart';

part 'battery_spec.freezed.dart';
part 'battery_spec.g.dart';

/// Mirrors `frontend/types/product.type.ts` (`IBatterySpec`).
@freezed
abstract class BatterySpec with _$BatterySpec {
  const factory BatterySpec({
    @Default(0) num voltage,
    @Default(0) num ampere_hour,
    @Default(0) num cca,
    @Default('') String battery_type,
    @Default('') String terminal_position,
    @Default('') String size_code,
  }) = _BatterySpec;

  factory BatterySpec.fromJson(Map<String, dynamic> json) =>
      _$BatterySpecFromJson(json);
}
