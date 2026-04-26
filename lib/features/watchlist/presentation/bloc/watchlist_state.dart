import 'package:equatable/equatable.dart';
import '../../domain/entities/market_index.dart';
import '../../domain/entities/stock.dart';

abstract class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => [];
}

class WatchlistInitial extends WatchlistState {
  const WatchlistInitial();
}

class WatchlistLoading extends WatchlistState {
  const WatchlistLoading();
}

class WatchlistLoaded extends WatchlistState {
  final List<Stock> watchlistStocks;
  final List<Stock> allWatchlistStocks;
  final List<MarketIndex> marketIndices;
  final List<Stock> allStocks;
  final List<Stock>? searchResults;
  final int activeTabIndex;
  final bool saveSuccess;
  final int bottomNavIndex;
  final List<Stock> draftStocks;
  final bool hasEditChanges;

  const WatchlistLoaded({
    required this.watchlistStocks,
    required this.allWatchlistStocks,
    required this.marketIndices,
    required this.allStocks,
    this.searchResults,
    this.activeTabIndex = 0,
    this.saveSuccess = false,
    this.bottomNavIndex = 0,
    this.draftStocks = const [],
    this.hasEditChanges = false,
  });

  WatchlistLoaded copyWith({
    List<Stock>? watchlistStocks,
    List<Stock>? allWatchlistStocks,
    List<MarketIndex>? marketIndices,
    List<Stock>? allStocks,
    List<Stock>? searchResults,
    int? activeTabIndex,
    bool? saveSuccess,
    bool clearSearch = false,
    int? bottomNavIndex,
    List<Stock>? draftStocks,
    bool? hasEditChanges,
  }) {
    return WatchlistLoaded(
      watchlistStocks: watchlistStocks ?? this.watchlistStocks,
      allWatchlistStocks: allWatchlistStocks ?? this.allWatchlistStocks,
      marketIndices: marketIndices ?? this.marketIndices,
      allStocks: allStocks ?? this.allStocks,
      searchResults: clearSearch ? null : (searchResults ?? this.searchResults),
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      saveSuccess: saveSuccess ?? this.saveSuccess,
      bottomNavIndex: bottomNavIndex ?? this.bottomNavIndex,
      draftStocks: draftStocks ?? this.draftStocks,
      hasEditChanges: hasEditChanges ?? this.hasEditChanges,
    );
  }

  @override
  List<Object?> get props => [
        watchlistStocks,
        allWatchlistStocks,
        marketIndices,
        allStocks,
        searchResults,
        activeTabIndex,
        saveSuccess,
        bottomNavIndex,
        draftStocks,
        hasEditChanges,
      ];
}

class WatchlistError extends WatchlistState {
  final String message;
  const WatchlistError({required this.message});

  @override
  List<Object?> get props => [message];
}
