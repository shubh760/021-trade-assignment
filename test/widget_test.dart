import 'package:flutter_test/flutter_test.dart';
import 'package:reorder_stock_assignment/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StockWatchlistApp());
    expect(find.text('Watchlist'), findsWidgets);
  });
}
