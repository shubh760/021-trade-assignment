import 'package:equatable/equatable.dart';

/// Pure domain entity — no Flutter or data-layer dependencies.
class Stock extends Equatable {
  final String symbol;
  final String companyName;
  final double price;
  final double changePercent;
  final List<double> sparklineData;
  final String sector;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.price,
    required this.changePercent,
    required this.sparklineData,
    required this.sector,
  });

  bool get isGain => changePercent >= 0;

  @override
  List<Object?> get props => [
        symbol,
        companyName,
        price,
        changePercent,
        sparklineData,
        sector,
      ];
}
