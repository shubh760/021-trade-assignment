import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/stock.dart';
import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';

class EditWatchlistScreen extends StatefulWidget {
  final String watchlistId;

  const EditWatchlistScreen({super.key, required this.watchlistId});

  @override
  State<EditWatchlistScreen> createState() => _EditWatchlistScreenState();
}

class _EditWatchlistScreenState extends State<EditWatchlistScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'My Favorites');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onReorder(int oldIndex, int newIndex) {
    context.read<WatchlistBloc>().add(
          DraftReorderEvent(oldIndex: oldIndex, newIndex: newIndex),
        );
  }

  void _onDelete(String symbol) {
    context
        .read<WatchlistBloc>()
        .add(DraftRemoveStockEvent(symbol: symbol));
  }

  void _onAddStock(Stock stock) {
    context
        .read<WatchlistBloc>()
        .add(DraftAddStockEvent(stock: stock));
  }

  void _onSave() {
    context.read<WatchlistBloc>().add(
          SaveWatchlistEvent(watchlistId: widget.watchlistId),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistBloc, WatchlistState>(
      // Listen for save success to show snackbar and pop
      listenWhen: (prev, curr) =>
          curr is WatchlistLoaded && curr.saveSuccess,
      listener: (context, state) {
        if (state is WatchlistLoaded && state.saveSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Watchlist saved!'),
              backgroundColor: AppColors.gain,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final loaded = state is WatchlistLoaded ? state : null;
        final draftStocks = loaded?.draftStocks ?? [];
        final hasChanges = loaded?.hasEditChanges ?? false;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(loaded),
          body: Column(
            children: [
              _buildNameField(),
              Expanded(child: _buildDraftList(draftStocks)),
              _buildBottomButtons(hasChanges),
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(WatchlistLoaded? loaded) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.chevron_left,
            size: 30, color: AppColors.accent),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Edit Watchlist',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryText,
        ),
      ),
      centerTitle: true,
      actions: [
        if (loaded != null)
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: AppColors.accent, size: 26),
            tooltip: 'Add stock',
            onPressed: () => _showAddStockSheet(loaded),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.divider),
      ),
    );
  }

  Widget _buildNameField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: TextField(
          controller: _nameController,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.primaryText,
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: InputBorder.none,
            suffixIcon: Icon(Icons.edit_outlined,
                size: 18, color: AppColors.hintText),
          ),
        ),
      ),
    );
  }

  Widget _buildDraftList(List<Stock> draftStocks) {
    if (draftStocks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.playlist_add, size: 52, color: AppColors.hintText),
            SizedBox(height: 12),
            Text(
              'Your watchlist is empty.\nTap + to add stocks.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: draftStocks.length,
      onReorder: _onReorder,
      proxyDecorator: (child, index, animation) => Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        shadowColor: Colors.black26,
        child: child,
      ),
      itemBuilder: (context, index) {
        final stock = draftStocks[index];
        return _buildEditTile(
          key: ValueKey(stock.symbol),
          stock: stock,
          index: index,
        );
      },
    );
  }

  Widget _buildEditTile({
    required Key key,
    required Stock stock,
    required int index,
  }) {
    final isGain = stock.isGain;
    final changeColor = isGain ? AppColors.gain : AppColors.loss;

    return Container(
      key: key,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: ReorderableDragStartListener(
          index: index,
          child: const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Icon(Icons.drag_handle,
                color: AppColors.hintText, size: 22),
          ),
        ),
        title: Text(
          stock.symbol,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.primaryText,
          ),
        ),
        subtitle: Text(
          stock.companyName,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.secondaryText,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${stock.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.primaryText,
                  ),
                ),
                Text(
                  '${isGain ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: changeColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _onDelete(stock.symbol),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.lossBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.delete_outline,
                    color: AppColors.loss, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons(bool hasChanges) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: hasChanges ? _onSave : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saveButton,
                disabledBackgroundColor:
                    AppColors.saveButton.withAlpha(100),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                'Save Changes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Manage All Watchlists — coming soon!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                    color: AppColors.manageButtonBorder, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Manage All Watchlists',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.manageButtonText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStockSheet(WatchlistLoaded state) {
    final available = state.allStocks
        .where((s) => !state.draftStocks.any((d) => d.symbol == s.symbol))
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      isScrollControlled: true,
      // Use BlocProvider.value so the sheet shares the same BLoC instance
      builder: (sheetCtx) => BlocProvider.value(
        value: context.read<WatchlistBloc>(),
        child: _AddStockSheet(
          available: available,
          onAdd: (stock) {
            _onAddStock(stock);
            Navigator.pop(sheetCtx);
          },
        ),
      ),
    );
  }
}

class _AddStockSheet extends StatelessWidget {
  final List<Stock> available;
  final void Function(Stock) onAdd;

  const _AddStockSheet({required this.available, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (_, controller) => Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Add Stocks',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: available.isEmpty
                ? const Center(
                    child: Text(
                      'All available stocks are already\nin your watchlist.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  )
                : ListView.separated(
                    controller: controller,
                    itemCount: available.length,
                    separatorBuilder: (_, x) => const Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: AppColors.divider,
                    ),
                    itemBuilder: (_, i) {
                      final stock = available[i];
                      final isGain = stock.isGain;
                      final changeColor =
                          isGain ? AppColors.gain : AppColors.loss;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 4),
                        title: Text(
                          stock.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          stock.companyName,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${stock.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Text(
                                  '${isGain ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: changeColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => onAdd(stock),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentLight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add,
                                    size: 18, color: AppColors.accent),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
