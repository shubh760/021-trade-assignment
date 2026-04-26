import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/stock.dart';
import '../../domain/usecases/add_stock_to_watchlist.dart';
import '../../domain/usecases/get_all_stocks.dart';
import '../../domain/usecases/get_market_indices.dart';
import '../../domain/usecases/get_watchlist_stocks.dart';
import '../../domain/usecases/remove_stock_from_watchlist.dart';
import '../../domain/usecases/reorder_stocks.dart';
import '../../../../core/usecases/usecase.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

const List<String> kTabSectors = [
  'all',
  'Tech Stocks',
  'Dividend Kings',
  'My Portfolio',
];

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final GetWatchlistStocks getWatchlistStocks;
  final GetMarketIndices getMarketIndices;
  final GetAllStocks getAllStocks;
  final AddStockToWatchlist addStockToWatchlist;
  final RemoveStockFromWatchlist removeStockFromWatchlist;
  final ReorderStocks reorderStocks;

  WatchlistBloc({
    required this.getWatchlistStocks,
    required this.getMarketIndices,
    required this.getAllStocks,
    required this.addStockToWatchlist,
    required this.removeStockFromWatchlist,
    required this.reorderStocks,
  }) : super(const WatchlistInitial()) {
    // Watchlist screen events
    on<LoadWatchlistEvent>(_onLoad);
    on<ChangeBottomNavEvent>(_onChangeBottomNav);
    on<SearchStocksEvent>(_onSearch);
    on<SwitchTabEvent>(_onSwitchTab);

    // Edit mode draft events
    on<InitEditModeEvent>(_onInitEditMode);
    on<DraftReorderEvent>(_onDraftReorder);
    on<DraftRemoveStockEvent>(_onDraftRemove);
    on<DraftAddStockEvent>(_onDraftAdd);
    on<SaveWatchlistEvent>(_onSaveWatchlist);

    // Direct events
    on<AddStockEvent>(_onAddStock);
    on<RemoveStockEvent>(_onRemoveStock);
    on<ReorderStocksEvent>(_onReorder);
  }

  Future<void> _onLoad(
      LoadWatchlistEvent event, Emitter<WatchlistState> emit) async {
    emit(const WatchlistLoading());
    try {
      final watchlistStocks = await getWatchlistStocks(
          WatchlistParams(watchlistId: event.watchlistId));
      final indices = await getMarketIndices(const NoParams());
      final all = await getAllStocks(const NoParams());

      emit(WatchlistLoaded(
        watchlistStocks: watchlistStocks,
        allWatchlistStocks: watchlistStocks,
        marketIndices: indices,
        allStocks: all,
        draftStocks: List.from(watchlistStocks),
      ));
    } catch (e) {
      emit(WatchlistError(message: e.toString()));
    }
  }

  void _onChangeBottomNav(
      ChangeBottomNavEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    emit(current.copyWith(bottomNavIndex: event.index));
  }

  void _onSearch(SearchStocksEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    if (event.query.isEmpty) {
      emit(current.copyWith(clearSearch: true));
      return;
    }
    final query = event.query.toLowerCase();
    final results = current.allStocks
        .where((s) =>
            s.symbol.toLowerCase().contains(query) ||
            s.companyName.toLowerCase().contains(query))
        .toList();
    emit(current.copyWith(searchResults: results));
  }

  void _onSwitchTab(SwitchTabEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    emit(current.copyWith(
      watchlistStocks:
          _filterByTab(current.allWatchlistStocks, event.tabIndex),
      activeTabIndex: event.tabIndex,
      clearSearch: true,
    ));
  }

  void _onInitEditMode(
      InitEditModeEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    emit(current.copyWith(
      draftStocks: List.from(current.allWatchlistStocks),
      hasEditChanges: false,
    ));
  }

  void _onDraftReorder(
      DraftReorderEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;

    final list = List<Stock>.from(current.draftStocks);
    int newIdx = event.newIndex;
    if (newIdx > event.oldIndex) newIdx--;
    final item = list.removeAt(event.oldIndex);
    list.insert(newIdx, item);

    emit(current.copyWith(draftStocks: list, hasEditChanges: true));
  }

  void _onDraftRemove(
      DraftRemoveStockEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;

    final list =
        current.draftStocks.where((s) => s.symbol != event.symbol).toList();
    emit(current.copyWith(draftStocks: list, hasEditChanges: true));
  }

  void _onDraftAdd(DraftAddStockEvent event, Emitter<WatchlistState> emit) {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;

    if (current.draftStocks.any((s) => s.symbol == event.stock.symbol)) return;

    final list = [...current.draftStocks, event.stock];
    emit(current.copyWith(draftStocks: list, hasEditChanges: true));
  }

  Future<void> _onSaveWatchlist(
      SaveWatchlistEvent event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    try {
      await reorderStocks(ReorderParams(
        watchlistId: event.watchlistId,
        reorderedStocks: current.draftStocks,
      ));

      final saved = List<Stock>.from(current.draftStocks);
      emit(current.copyWith(
        watchlistStocks: _filterByTab(saved, current.activeTabIndex),
        allWatchlistStocks: saved,
        draftStocks: saved,
        hasEditChanges: false,
        saveSuccess: true,
      ));
      emit(current.copyWith(
        watchlistStocks: _filterByTab(saved, current.activeTabIndex),
        allWatchlistStocks: saved,
        draftStocks: saved,
        hasEditChanges: false,
        saveSuccess: false,
      ));
    } catch (e) {
      emit(WatchlistError(message: e.toString()));
    }
  }

  Future<void> _onAddStock(
      AddStockEvent event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    try {
      await addStockToWatchlist(
          AddStockParams(watchlistId: event.watchlistId, stock: event.stock));
      final updated = await getWatchlistStocks(
          WatchlistParams(watchlistId: event.watchlistId));
      emit(current.copyWith(
        watchlistStocks: _filterByTab(updated, current.activeTabIndex),
        allWatchlistStocks: updated,
        draftStocks: updated,
      ));
    } catch (e) {
      emit(WatchlistError(message: e.toString()));
    }
  }

  Future<void> _onRemoveStock(
      RemoveStockEvent event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    try {
      await removeStockFromWatchlist(
          RemoveStockParams(watchlistId: event.watchlistId, symbol: event.symbol));
      final updated = await getWatchlistStocks(
          WatchlistParams(watchlistId: event.watchlistId));
      emit(current.copyWith(
        watchlistStocks: _filterByTab(updated, current.activeTabIndex),
        allWatchlistStocks: updated,
        draftStocks: updated,
      ));
    } catch (e) {
      emit(WatchlistError(message: e.toString()));
    }
  }

  Future<void> _onReorder(
      ReorderStocksEvent event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = state as WatchlistLoaded;
    final list = List<Stock>.from(current.allWatchlistStocks);
    int newIdx = event.newIndex;
    if (newIdx > event.oldIndex) newIdx--;
    final item = list.removeAt(event.oldIndex);
    list.insert(newIdx, item);
    emit(current.copyWith(
      watchlistStocks: _filterByTab(list, current.activeTabIndex),
      allWatchlistStocks: list,
      draftStocks: list,
    ));
  }


  List<Stock> _filterByTab(List<Stock> stocks, int tabIndex) {
    if (tabIndex == 0) return stocks;
    final sector = kTabSectors[tabIndex];
    return stocks.where((s) => s.sector == sector).toList();
  }
}
