import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../entities/stock.dart';
import '../repositories/watchlist_repository.dart';

class ReorderStocks implements UseCase<void, ReorderParams> {
  final WatchlistRepository repository;
  const ReorderStocks(this.repository);

  @override
  Future<void> call(ReorderParams params) {
    return repository.reorderStocks(
        params.watchlistId, params.reorderedStocks);
  }
}

class ReorderParams extends Equatable {
  final String watchlistId;
  final List<Stock> reorderedStocks;
  const ReorderParams(
      {required this.watchlistId, required this.reorderedStocks});

  @override
  List<Object> get props => [watchlistId, reorderedStocks];
}
