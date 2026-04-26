import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';
import '../widgets/market_index_card.dart';
import '../widgets/stock_list_tile.dart';
import '../widgets/watchlist_tab_bar.dart';
import 'edit_watchlist_screen.dart';

/// Screen 1 — Watchlist viewer.
///
/// Pure [StatefulWidget] only because [TextEditingController] requires a
/// lifecycle owner for [dispose]. There is NO [setState] call anywhere —
/// every piece of mutable state is read from and written to [WatchlistBloc].
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  static const String _watchlistId = 'watchlist_1';

  /// Only kept here for the [TextField] widget binding and [dispose].
  /// Its changes are immediately forwarded to the BLoC — no setState.
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<WatchlistBloc>().add(
          const LoadWatchlistEvent(watchlistId: _watchlistId),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Event dispatchers — all state mutations go through BLoC ──────────────

  void _onSearch(String query) {
    context.read<WatchlistBloc>().add(SearchStocksEvent(query: query));
  }

  void _onTabSelected(int index) {
    _searchController.clear();
    context.read<WatchlistBloc>().add(SwitchTabEvent(tabIndex: index));
  }

  void _onNavTap(int index) {
    context.read<WatchlistBloc>().add(ChangeBottomNavEvent(index: index));
  }

  void _openEditScreen() {
    // Seed the draft in BLoC before navigating
    context
        .read<WatchlistBloc>()
        .add(const InitEditModeEvent(watchlistId: _watchlistId));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<WatchlistBloc>(),
          child: const EditWatchlistScreen(watchlistId: _watchlistId),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(child: _buildBody(state)),
          bottomNavigationBar: _buildBottomNav(state),
        );
      },
    );
  }

  Widget _buildBody(WatchlistState state) {
    if (state is WatchlistLoading || state is WatchlistInitial) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }
    if (state is WatchlistError) {
      return Center(
          child: Text(state.message,
              style: const TextStyle(color: AppColors.loss)));
    }
    if (state is WatchlistLoaded) {
      return _buildLoaded(state);
    }
    return const SizedBox.shrink();
  }

  Widget _buildLoaded(WatchlistLoaded state) {
    final displayStocks = state.searchResults ?? state.watchlistStocks;

    return CustomScrollView(
      slivers: [
        // ── Header ────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Watchlist',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                    letterSpacing: -0.5,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Icon(Icons.person_outline,
                      size: 22, color: AppColors.primaryText),
                ),
              ],
            ),
          ),
        ),

        // ── Market Index Cards ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: SizedBox(
              height: 88,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.marketIndices.length,
                itemBuilder: (context, i) =>
                    MarketIndexCard(index: state.marketIndices[i]),
              ),
            ),
          ),
        ),

        // ── Search Bar ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.searchBar,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearch,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.primaryText),
                decoration: const InputDecoration(
                  hintText: 'Search for instruments',
                  hintStyle:
                      TextStyle(fontSize: 14, color: AppColors.hintText),
                  prefixIcon: Icon(Icons.search,
                      color: AppColors.hintText, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),
        ),

        // ── Tab Bar ───────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: WatchlistTabBar(
              activeIndex: state.activeTabIndex,
              onTabSelected: _onTabSelected,
            ),
          ),
        ),

        // ── Sort & Edit Row ───────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: _openEditScreen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.sort,
                            size: 16, color: AppColors.primaryText),
                        SizedBox(width: 6),
                        Text('Sort & Edit',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText)),
                        SizedBox(width: 6),
                        Icon(Icons.tune,
                            size: 15, color: AppColors.primaryText),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Stock List ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: displayStocks.isEmpty
                ? _buildEmptyState(state)
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayStocks.length,
                    separatorBuilder: (_, x) => const Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: AppColors.divider,
                    ),
                    itemBuilder: (context, i) =>
                        StockListTile(stock: displayStocks[i]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(WatchlistLoaded state) {
    final isSearch = state.searchResults != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearch ? Icons.search_off : Icons.bar_chart,
            size: 48,
            color: AppColors.hintText,
          ),
          const SizedBox(height: 12),
          Text(
            isSearch
                ? 'No stocks match your search'
                : 'No stocks in this category.\nTap Sort & Edit to add some.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 14, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  /// Bottom nav reads index from BLoC state — no [setState] involved.
  Widget _buildBottomNav(WatchlistState state) {
    final currentIndex =
        state is WatchlistLoaded ? state.bottomNavIndex : 0;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: _onNavTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.secondaryText,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt_outlined),
          activeIcon: Icon(Icons.list_alt),
          label: 'Watchlist',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pie_chart_outline),
          activeIcon: Icon(Icons.pie_chart),
          label: 'Portfolio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
