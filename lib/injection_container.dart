import 'package:get_it/get_it.dart';
import 'features/watchlist/data/datasources/stock_local_datasource.dart';
import 'features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'features/watchlist/domain/repositories/watchlist_repository.dart';
import 'features/watchlist/domain/usecases/add_stock_to_watchlist.dart';
import 'features/watchlist/domain/usecases/get_all_stocks.dart';
import 'features/watchlist/domain/usecases/get_market_indices.dart';
import 'features/watchlist/domain/usecases/get_watchlist_stocks.dart';
import 'features/watchlist/domain/usecases/remove_stock_from_watchlist.dart';
import 'features/watchlist/domain/usecases/reorder_stocks.dart';
import 'features/watchlist/presentation/bloc/watchlist_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // ── Bloc
  sl.registerFactory(
    () => WatchlistBloc(
      getWatchlistStocks: sl(),
      getMarketIndices: sl(),
      getAllStocks: sl(),
      addStockToWatchlist: sl(),
      removeStockFromWatchlist: sl(),
      reorderStocks: sl(),
    ),
  );

  // ── Use Cases
  sl.registerLazySingleton(() => GetWatchlistStocks(sl()));
  sl.registerLazySingleton(() => GetMarketIndices(sl()));
  sl.registerLazySingleton(() => GetAllStocks(sl()));
  sl.registerLazySingleton(() => AddStockToWatchlist(sl()));
  sl.registerLazySingleton(() => RemoveStockFromWatchlist(sl()));
  sl.registerLazySingleton(() => ReorderStocks(sl()));

  // ── Repository
  sl.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(localDataSource: sl()),
  );

  // ── Data Sources
  sl.registerLazySingleton<StockLocalDataSource>(
    () => StockLocalDataSourceImpl(),
  );
}
