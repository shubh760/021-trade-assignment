import 'package:equatable/equatable.dart';
import '../../domain/entities/stock.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

class LoadWatchlistEvent extends WatchlistEvent {
  final String watchlistId;
  const LoadWatchlistEvent({required this.watchlistId});

  @override
  List<Object?> get props => [watchlistId];
}

class ChangeBottomNavEvent extends WatchlistEvent {
  final int index;
  const ChangeBottomNavEvent({required this.index});

  @override
  List<Object?> get props => [index];
}

class SearchStocksEvent extends WatchlistEvent {
  final String query;
  const SearchStocksEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

class SwitchTabEvent extends WatchlistEvent {
  final int tabIndex;
  const SwitchTabEvent({required this.tabIndex});

  @override
  List<Object?> get props => [tabIndex];
}

class InitEditModeEvent extends WatchlistEvent {
  final String watchlistId;
  const InitEditModeEvent({required this.watchlistId});

  @override
  List<Object?> get props => [watchlistId];
}

class DraftReorderEvent extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;
  const DraftReorderEvent({required this.oldIndex, required this.newIndex});

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class DraftRemoveStockEvent extends WatchlistEvent {
  final String symbol;
  const DraftRemoveStockEvent({required this.symbol});

  @override
  List<Object?> get props => [symbol];
}

class DraftAddStockEvent extends WatchlistEvent {
  final Stock stock;
  const DraftAddStockEvent({required this.stock});

  @override
  List<Object?> get props => [stock];
}

class SaveWatchlistEvent extends WatchlistEvent {
  final String watchlistId;
  const SaveWatchlistEvent({required this.watchlistId});

  @override
  List<Object?> get props => [watchlistId];
}

class AddStockEvent extends WatchlistEvent {
  final String watchlistId;
  final Stock stock;
  const AddStockEvent({required this.watchlistId, required this.stock});

  @override
  List<Object?> get props => [watchlistId, stock];
}

class RemoveStockEvent extends WatchlistEvent {
  final String watchlistId;
  final String symbol;
  const RemoveStockEvent({required this.watchlistId, required this.symbol});

  @override
  List<Object?> get props => [watchlistId, symbol];
}

class ReorderStocksEvent extends WatchlistEvent {
  final String watchlistId;
  final int oldIndex;
  final int newIndex;
  const ReorderStocksEvent({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object?> get props => [watchlistId, oldIndex, newIndex];
}
