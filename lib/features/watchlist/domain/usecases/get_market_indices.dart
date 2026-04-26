import '../../../../core/usecases/usecase.dart';
import '../entities/market_index.dart';
import '../repositories/watchlist_repository.dart';

class GetMarketIndices implements UseCase<List<MarketIndex>, NoParams> {
  final WatchlistRepository repository;
  const GetMarketIndices(this.repository);

  @override
  Future<List<MarketIndex>> call(NoParams params) {
    return repository.getMarketIndices();
  }
}
