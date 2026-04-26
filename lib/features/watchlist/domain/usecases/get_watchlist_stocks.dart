import '../../../../core/usecases/usecase.dart';
import '../entities/stock.dart';
import '../repositories/watchlist_repository.dart';
import 'package:equatable/equatable.dart';

class GetWatchlistStocks implements UseCase<List<Stock>, WatchlistParams> {
  final WatchlistRepository repository;
  const GetWatchlistStocks(this.repository);

  @override
  Future<List<Stock>> call(WatchlistParams params) {
    return repository.getWatchlistStocks(params.watchlistId);
  }
}

class WatchlistParams extends Equatable {
  final String watchlistId;
  const WatchlistParams({required this.watchlistId});

  @override
  List<Object> get props => [watchlistId];
}
