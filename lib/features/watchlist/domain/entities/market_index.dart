import 'package:equatable/equatable.dart';

/// Pure domain entity for market index (S&P 500, Nifty 50, NASDAQ).
class MarketIndex extends Equatable {
  final String name;
  final double value;
  final double changePercent;
  final List<double> sparklineData;

  const MarketIndex({
    required this.name,
    required this.value,
    required this.changePercent,
    required this.sparklineData,
  });

  bool get isGain => changePercent >= 0;

  @override
  List<Object?> get props => [name, value, changePercent, sparklineData];
}
