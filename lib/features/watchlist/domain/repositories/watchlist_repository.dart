import '../entities/market_index.dart';
import '../entities/stock.dart';


abstract class WatchlistRepository {

  Future<List<Stock>> getWatchlistStocks(String watchlistId);

  Future<List<MarketIndex>> getMarketIndices();

  Future<List<Stock>> getAllStocks();

  Future<void> addStockToWatchlist(String watchlistId, Stock stock);

  Future<void> removeStockFromWatchlist(String watchlistId, String symbol);

  Future<void> reorderStocks(String watchlistId, List<Stock> reorderedStocks);
}
