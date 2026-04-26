import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../repositories/watchlist_repository.dart';

class RemoveStockFromWatchlist implements UseCase<void, RemoveStockParams> {
  final WatchlistRepository repository;
  const RemoveStockFromWatchlist(this.repository);

  @override
  Future<void> call(RemoveStockParams params) {
    return repository.removeStockFromWatchlist(
        params.watchlistId, params.symbol);
  }
}

class RemoveStockParams extends Equatable {
  final String watchlistId;
  final String symbol;
  const RemoveStockParams(
      {required this.watchlistId, required this.symbol});

  @override
  List<Object> get props => [watchlistId, symbol];
}
