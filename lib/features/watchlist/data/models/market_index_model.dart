import '../../domain/entities/market_index.dart';

/// Data model — extends the domain entity with serialization helpers.
class MarketIndexModel extends MarketIndex {
  const MarketIndexModel({
    required super.name,
    required super.value,
    required super.changePercent,
    required super.sparklineData,
  });

  factory MarketIndexModel.fromMap(Map<String, dynamic> map) {
    return MarketIndexModel(
      name: map['name'] as String,
      value: (map['value'] as num).toDouble(),
      changePercent: (map['changePercent'] as num).toDouble(),
      sparklineData: List<double>.from(
          (map['sparklineData'] as List).map((e) => (e as num).toDouble())),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'value': value,
      'changePercent': changePercent,
      'sparklineData': sparklineData,
    };
  }
}
