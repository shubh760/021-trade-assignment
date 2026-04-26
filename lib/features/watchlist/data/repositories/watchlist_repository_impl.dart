import '../../domain/entities/market_index.dart';
import '../../domain/entities/stock.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/stock_local_datasource.dart';
import '../models/stock_model.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final StockLocalDataSource localDataSource;

  const WatchlistRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Stock>> getWatchlistStocks(String watchlistId) async {
    return localDataSource.getWatchlistStocks(watchlistId);
  }

  @override
  Future<List<MarketIndex>> getMarketIndices() async {
    return localDataSource.getMarketIndices();
  }

  @override
  Future<List<Stock>> getAllStocks() async {
    return localDataSource.getAllStocks();
  }

  @override
  Future<void> addStockToWatchlist(String watchlistId, Stock stock) async {
    final current = await localDataSource.getWatchlistStocks(watchlistId);
    if (current.any((s) => s.symbol == stock.symbol)) return;
    final updated = [...current, _toModel(stock)];
    await localDataSource.saveWatchlist(watchlistId, updated);
  }

  @override
  Future<void> removeStockFromWatchlist(
      String watchlistId, String symbol) async {
    final current = await localDataSource.getWatchlistStocks(watchlistId);
    final updated = current.where((s) => s.symbol != symbol).toList();
    await localDataSource.saveWatchlist(watchlistId, updated);
  }

  @override
  Future<void> reorderStocks(
      String watchlistId, List<Stock> reorderedStocks) async {
    final models = reorderedStocks.map(_toModel).toList();
    await localDataSource.saveWatchlist(watchlistId, models);
  }

  StockModel _toModel(Stock stock) {
    return StockModel(
      symbol: stock.symbol,
      companyName: stock.companyName,
      price: stock.price,
      changePercent: stock.changePercent,
      sparklineData: stock.sparklineData,
      sector: stock.sector,
    );
  }
}
