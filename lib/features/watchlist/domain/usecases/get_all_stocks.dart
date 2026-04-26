import '../../../../core/usecases/usecase.dart';
import '../entities/stock.dart';
import '../repositories/watchlist_repository.dart';

class GetAllStocks implements UseCase<List<Stock>, NoParams> {
  final WatchlistRepository repository;
  const GetAllStocks(this.repository);

  @override
  Future<List<Stock>> call(NoParams params) {
    return repository.getAllStocks();
  }
}
