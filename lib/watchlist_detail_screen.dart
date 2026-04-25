import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/bloc/watchlist_bloc.dart';
import 'package:trading_app/bloc/watchlist_event.dart';
import 'package:trading_app/bloc/watchlist_state.dart';
import 'package:trading_app/models/stock.dart';
import 'package:trading_app/models/watchlist.dart';
import 'package:trading_app/widgets/stock_item_widget.dart';
import 'package:trading_app/repositories/watchlist_repository.dart';

class WatchlistDetailScreen extends StatefulWidget {
  final Watchlist watchlist;
  
  const WatchlistDetailScreen({
    Key? key, 
    required this.watchlist,
  }) : super(key: key);

  @override
  State<WatchlistDetailScreen> createState() => _WatchlistDetailScreenState();
}

class _WatchlistDetailScreenState extends State<WatchlistDetailScreen> {
  bool _isEditMode = false;
  final Set<String> _selectedStocks = {};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Edit ${widget.watchlist.name}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isEditMode)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditMode = false;
                  _selectedStocks.clear();
                });
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: BlocProvider(
        create: (context) => WatchlistBloc(repository: WatchlistRepository())
          ..add(LoadWatchlistStocks(widget.watchlist.id)),
        child: Column(
          children: [
            Container(
                width: double.infinity, // IMPORTANT
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                alignment: Alignment.centerLeft, // FORCE LEFT
                child: Text(
                  widget.watchlist.name,
                  textAlign: TextAlign.left, // EXTRA SAFETY
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            // Edit other watchlists button
            if (!_isEditMode)
            // Stocks List with checkboxes in edit mode
            Expanded(
              child: BlocBuilder<WatchlistBloc, WatchlistState>(
                builder: (context, state) {
                  if (state is WatchlistLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is WatchlistStocksLoaded) {
                    if (state.stocks.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildStocksList(context, state);
                  } else if (state is WatchlistError) {
                    return _buildErrorState(state.message);
                  }
                  return const SizedBox();
                },
              ),
            ),
            // Save button at bottom
            if (_isEditMode)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedStocks.isEmpty
                        ? null
                        : () {
                            _confirmRemoveStocks(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Remove (${_selectedStocks.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            if (!_isEditMode)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _isEditMode = true;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Edit other watchlists',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Save logic
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Watchlist saved successfully'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Save Watchlist',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

    Widget _buildStocksList(BuildContext context, WatchlistStocksLoaded state) {
      final stocks = List<Stock>.from(state.stocks); // make mutable copy

      return ReorderableListView.builder(
        itemCount: stocks.length,

        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex--;

            final item = stocks.removeAt(oldIndex);
            stocks.insert(newIndex, item);
          });

          // OPTIONAL: send new order to backend / bloc
          // context.read<WatchlistBloc>().add(ReorderStocks(stocks));
        },

        itemBuilder: (context, index) {
          final stock = stocks[index];

          return Container(
            key: ValueKey(stock.symbol), // IMPORTANT

            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),

            child: Row(
              children: [
                // Drag handle
                const Icon(Icons.drag_handle, color: Colors.grey),

                const SizedBox(width: 12),

                // Stock name
                Expanded(
                  child: Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // Delete icon
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    context.read<WatchlistBloc>().add(
                      RemoveStock(stock.symbol, widget.watchlist.id),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.remove_circle_outline,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No stocks in ${widget.watchlist.name}',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<WatchlistBloc>().add(LoadWatchlistStocks(widget.watchlist.id));
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveStocks(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove Stocks'),
          content: Text('Are you sure you want to remove ${_selectedStocks.length} stock(s) from ${widget.watchlist.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                for (var symbol in _selectedStocks) {
                  context.read<WatchlistBloc>().add(
                    RemoveStock(symbol, widget.watchlist.id)
                  );
                }
                setState(() {
                  _selectedStocks.clear();
                  _isEditMode = false;
                });
                Navigator.pop(context);
                
                // Show snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Removed ${_selectedStocks.length} stock(s)'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }
}