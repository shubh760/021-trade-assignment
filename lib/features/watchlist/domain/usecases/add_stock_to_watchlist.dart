import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../entities/stock.dart';
import '../repositories/watchlist_repository.dart';

class AddStockToWatchlist implements UseCase<void, AddStockParams> {
  final WatchlistRepository repository;
  const AddStockToWatchlist(this.repository);

  @override
  Future<void> call(AddStockParams params) {
    return repository.addStockToWatchlist(params.watchlistId, params.stock);
  }
}

class AddStockParams extends Equatable {
  final String watchlistId;
  final Stock stock;
  const AddStockParams({required this.watchlistId, required this.stock});

  @override
  List<Object> get props => [watchlistId, stock];
}
