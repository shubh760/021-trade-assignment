import '../../domain/entities/stock.dart';

/// Data model — extends the domain entity with serialization helpers.
class StockModel extends Stock {
  const StockModel({
    required super.symbol,
    required super.companyName,
    required super.price,
    required super.changePercent,
    required super.sparklineData,
    required super.sector,
  });

  factory StockModel.fromMap(Map<String, dynamic> map) {
    return StockModel(
      symbol: map['symbol'] as String,
      companyName: map['companyName'] as String,
      price: (map['price'] as num).toDouble(),
      changePercent: (map['changePercent'] as num).toDouble(),
      sparklineData: List<double>.from(
          (map['sparklineData'] as List).map((e) => (e as num).toDouble())),
      sector: map['sector'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'symbol': symbol,
      'companyName': companyName,
      'price': price,
      'changePercent': changePercent,
      'sparklineData': sparklineData,
      'sector': sector,
    };
  }
}
