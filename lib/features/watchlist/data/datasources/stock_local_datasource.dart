import '../models/market_index_model.dart';
import '../models/stock_model.dart';

/// Abstract interface for the local data source.
abstract class StockLocalDataSource {
  Future<List<StockModel>> getAllStocks();
  Future<List<MarketIndexModel>> getMarketIndices();
  Future<List<StockModel>> getWatchlistStocks(String watchlistId);
  Future<void> saveWatchlist(String watchlistId, List<StockModel> stocks);
}

/// Concrete implementation backed by an in-memory static dataset.
class StockLocalDataSourceImpl implements StockLocalDataSource {
  // In-memory storage for watchlists keyed by watchlistId
  final Map<String, List<StockModel>> _watchlists = {};

  // ─── Static mock dataset ──────────────────────────────────────────────────

  static final List<StockModel> _allStocks = [
    StockModel(
      symbol: 'AAPL',
      companyName: 'Apple Inc.',
      price: 175.50,
      changePercent: 1.50,
      sparklineData: [168.0, 170.5, 169.2, 171.8, 173.0, 172.4, 174.1, 175.5],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'TSLA',
      companyName: 'Tesla Inc.',
      price: 250.20,
      changePercent: -2.10,
      sparklineData: [258.0, 256.3, 255.7, 253.2, 251.8, 252.5, 251.0, 250.2],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'GOOG',
      companyName: 'Alphabet Inc.',
      price: 130.10,
      changePercent: 0.80,
      sparklineData: [127.8, 128.5, 128.2, 129.0, 129.5, 129.8, 130.0, 130.1],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'MSFT',
      companyName: 'Microsoft Corp.',
      price: 330.45,
      changePercent: 1.10,
      sparklineData: [326.0, 327.5, 328.0, 327.8, 329.0, 329.5, 330.2, 330.5],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'AMZN',
      companyName: 'Amazon.com Inc.',
      price: 135.90,
      changePercent: -0.40,
      sparklineData: [137.2, 136.8, 137.0, 136.5, 136.2, 135.8, 136.0, 135.9],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'NVDA',
      companyName: 'NVIDIA Corp.',
      price: 495.50,
      changePercent: 2.30,
      sparklineData: [480.0, 483.5, 486.2, 488.0, 490.5, 492.0, 494.3, 495.5],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'META',
      companyName: 'Meta Platforms',
      price: 312.80,
      changePercent: 1.75,
      sparklineData: [305.0, 307.2, 308.5, 309.0, 310.2, 311.5, 312.0, 312.8],
      sector: 'Tech Stocks',
    ),
    StockModel(
      symbol: 'JNJ',
      companyName: 'Johnson & Johnson',
      price: 155.20,
      changePercent: 0.30,
      sparklineData: [154.5, 154.6, 154.8, 154.9, 155.0, 155.1, 155.2, 155.2],
      sector: 'Dividend Kings',
    ),
    StockModel(
      symbol: 'KO',
      companyName: 'Coca-Cola Co.',
      price: 62.50,
      changePercent: 0.20,
      sparklineData: [62.0, 62.1, 62.2, 62.2, 62.3, 62.4, 62.4, 62.5],
      sector: 'Dividend Kings',
    ),
    StockModel(
      symbol: 'PG',
      companyName: 'Procter & Gamble',
      price: 148.90,
      changePercent: 0.15,
      sparklineData: [148.5, 148.6, 148.6, 148.7, 148.8, 148.8, 148.9, 148.9],
      sector: 'Dividend Kings',
    ),
    StockModel(
      symbol: 'MMM',
      companyName: '3M Company',
      price: 101.40,
      changePercent: -0.55,
      sparklineData: [102.0, 101.8, 101.9, 101.7, 101.6, 101.5, 101.4, 101.4],
      sector: 'Dividend Kings',
    ),
    StockModel(
      symbol: 'VZ',
      companyName: 'Verizon Comm.',
      price: 38.75,
      changePercent: 0.10,
      sparklineData: [38.5, 38.6, 38.6, 38.7, 38.7, 38.7, 38.7, 38.75],
      sector: 'Dividend Kings',
    ),
    StockModel(
      symbol: 'BRK',
      companyName: 'Berkshire Hathaway',
      price: 358.20,
      changePercent: 0.65,
      sparklineData: [355.0, 355.8, 356.5, 357.0, 357.4, 357.8, 358.0, 358.2],
      sector: 'My Portfolio',
    ),
    StockModel(
      symbol: 'JPM',
      companyName: 'JPMorgan Chase',
      price: 193.60,
      changePercent: 1.20,
      sparklineData: [190.2, 191.0, 191.8, 192.5, 193.0, 193.2, 193.5, 193.6],
      sector: 'My Portfolio',
    ),
    StockModel(
      symbol: 'V',
      companyName: 'Visa Inc.',
      price: 247.30,
      changePercent: -0.30,
      sparklineData: [248.2, 248.0, 247.8, 247.6, 247.5, 247.3, 247.3, 247.3],
      sector: 'My Portfolio',
    ),
  ];

  static final List<MarketIndexModel> _marketIndices = [
    MarketIndexModel(
      name: 'S&P 500',
      value: 4320.50,
      changePercent: 1.20,
      sparklineData: [4260.0, 4275.0, 4270.0, 4285.0, 4295.0, 4310.0, 4315.0, 4320.5],
    ),
    MarketIndexModel(
      name: 'Nifty 50',
      value: 19500.00,
      changePercent: -0.50,
      sparklineData: [19620.0, 19590.0, 19570.0, 19555.0, 19540.0, 19520.0, 19510.0, 19500.0],
    ),
    MarketIndexModel(
      name: 'NASDAQ',
      value: 13400.80,
      changePercent: 0.90,
      sparklineData: [13280.0, 13300.0, 13310.0, 13330.0, 13350.0, 13370.0, 13390.0, 13400.8],
    ),
  ];

  // Default watchlist seed
  static const String _defaultWatchlistId = 'watchlist_1';
  static final List<String> _defaultSymbols = [
    'AAPL', 'TSLA', 'GOOG', 'MSFT', 'AMZN',
  ];

  StockLocalDataSourceImpl() {
    // Seed the default watchlist
    _watchlists[_defaultWatchlistId] = _allStocks
        .where((s) => _defaultSymbols.contains(s.symbol))
        .toList();
  }

  @override
  Future<List<StockModel>> getAllStocks() async => List.from(_allStocks);

  @override
  Future<List<MarketIndexModel>> getMarketIndices() async =>
      List.from(_marketIndices);

  @override
  Future<List<StockModel>> getWatchlistStocks(String watchlistId) async {
    return List.from(_watchlists[watchlistId] ?? []);
  }

  @override
  Future<void> saveWatchlist(
      String watchlistId, List<StockModel> stocks) async {
    _watchlists[watchlistId] = List.from(stocks);
  }
}
