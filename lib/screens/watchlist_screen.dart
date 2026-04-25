import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/bloc/watchlist_bloc.dart';
import 'package:trading_app/bloc/watchlist_event.dart';
import 'package:trading_app/bloc/watchlist_state.dart';
import 'package:trading_app/models/watchlist.dart';
import 'package:trading_app/watchlist_detail_screen.dart';
import 'package:trading_app/widgets/stock_item_widget.dart';
import 'package:trading_app/widgets/market_header_widget.dart';
import 'package:trading_app/repositories/watchlist_repository.dart';
import 'package:trading_app/models/stock.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({Key? key}) : super(key: key);

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  bool _isReorderEnabled = false;
  String _selectedSortBy = 'default';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocProvider(
        create: (context) => WatchlistBloc(repository: WatchlistRepository())
          ..add(LoadWatchlists()),
        child: Column(
          children: [
            const SizedBox(height: 60), 
            // Market Header
            const MarketHeaderWidget(
              sensexValue: 1225.55,
              sensexChange: 144.50,
              sensexChangePercent: 13.3,
              niftyValue: 54173.40,
              niftyChange: -13.50,
              niftyChangePercent: -0.02,
              bankNiftyValue: 45678.90,
              bankNiftyChange: 123.45,
              bankNiftyChangePercent: 0.27,
            ),
            _buildSearchBar(),
            BlocBuilder<WatchlistBloc, WatchlistState>(
              buildWhen: (previous, current) {
                return current is WatchlistsLoaded || current is WatchlistStocksLoaded;
              },
              builder: (context, state) {
                if (state is WatchlistsLoaded) {
                  return _buildWatchlistSelector(context, state);
                } else if (state is WatchlistStocksLoaded) {
                  return FutureBuilder(
                    future: WatchlistRepository().getWatchlists(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final watchlists = snapshot.data as List<Watchlist>;
                        return _buildWatchlistSelectorFromList(
                          context, 
                          watchlists, 
                          state.currentWatchlistId
                        );
                      }
                      return const SizedBox();
                    },
                  );
                }
                return const SizedBox();
              },
            ),
            if (_selectedSortBy != 'default')
              _buildSortIndicator(),
            // Stocks List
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
            _buildBottomNavigationBar(),
          ],
        ),
      ),
    );
  }


  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: color ?? Colors.grey.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color ?? Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchlistSelector(BuildContext context, WatchlistsLoaded state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,  
        crossAxisAlignment: CrossAxisAlignment.center, 
          children: [
            ...state.watchlists.asMap().entries.map((entry) {
              final index = entry.key;
              final watchlist = entry.value;
              final isSelected = watchlist.id == state.selectedWatchlistId;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WatchlistDetailScreen(
                          watchlist: watchlist,
                        ),
                      ),
                    );
                      context.read<WatchlistBloc>().add(SelectWatchlist(watchlist.id));
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        watchlist.name,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.black : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                  if (index < state.watchlists.length - 1)
                    Container(
                      width: 1,
                      height: 20,
                      color: Colors.grey.shade300,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildWatchlistSelectorFromList(
    BuildContext context, 
    List<Watchlist> watchlists, 
    String selectedWatchlistId
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start, 
        crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ...watchlists.asMap().entries.map((entry) {
              final index = entry.key;
              final watchlist = entry.value;
              final isSelected = watchlist.id == selectedWatchlistId;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WatchlistDetailScreen(
                          watchlist: watchlist,
                        ),
                      ),
                    );
                      context.read<WatchlistBloc>().add(SelectWatchlist(watchlist.id));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Text(
                        watchlist.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.black : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                  if (index < watchlists.length - 1)
                    Container(
                      width: 1,
                      height: 20,
                      color: Colors.grey.shade300,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search for instruments',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey.shade400),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSortIndicator() {
    String sortText = '';
    switch (_selectedSortBy) {
      case 'symbol':
        sortText = 'Symbol';
        break;
      case 'price':
        sortText = 'Price';
        break;
      case 'change':
        sortText = 'Change %';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          Icon(Icons.sort, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            'Sort by: $sortText',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedSortBy = 'default';
              });
              context.read<WatchlistBloc>().add(const SortWatchlist('default'));
            },
            child: Icon(
              Icons.close,
              size: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStocksList(BuildContext context, WatchlistStocksLoaded state) {
    List<Stock> filteredStocks = state.stocks;
    if (_searchQuery.isNotEmpty) {
      filteredStocks = state.stocks.where((stock) {
        return stock.symbol.toLowerCase().contains(_searchQuery) ||
               stock.name.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    if (filteredStocks.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No results found for "$_searchQuery"',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    if (_isReorderEnabled) {
      return ReorderableListView.builder(
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          context.read<WatchlistBloc>().add(
                ReorderStocks(oldIndex: oldIndex, newIndex: newIndex),
              );
        },
        itemCount: filteredStocks.length,
        itemBuilder: (context, index) {
          final stock = filteredStocks[index];
          return StockItemWidget(
            key: Key('${stock.symbol}_${stock.exchange}_$index'),
            stock: stock,
            isReordering: true,
          );
        },
      );
    }

    return ListView.builder(
      itemCount: filteredStocks.length,
      itemBuilder: (context, index) {
        final stock = filteredStocks[index];
        return StockItemWidget(
          key: Key('${stock.symbol}_${stock.exchange}_$index'),
          stock: stock,
          onLongPress: () => _showStockOptions(context, stock),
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
            'No stocks in this watchlist',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add stocks',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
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
              context.read<WatchlistBloc>().add(LoadWatchlists());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'GTT+',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Portfolio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Funds',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort by',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Default'),
                leading: const Icon(Icons.restore),
                onTap: () {
                  setState(() => _selectedSortBy = 'default');
                  context.read<WatchlistBloc>().add(const SortWatchlist('default'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Symbol'),
                leading: const Icon(Icons.text_fields),
                onTap: () {
                  setState(() => _selectedSortBy = 'symbol');
                  context.read<WatchlistBloc>().add(const SortWatchlist('symbol'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Price'),
                leading: const Icon(Icons.attach_money),
                onTap: () {
                  setState(() => _selectedSortBy = 'price');
                  context.read<WatchlistBloc>().add(const SortWatchlist('price'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Change %'),
                leading: const Icon(Icons.trending_up),
                onTap: () {
                  setState(() => _selectedSortBy = 'change');
                  context.read<WatchlistBloc>().add(const SortWatchlist('change'));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditWatchlistDialog() {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Watchlist'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Watchlist Name',
              hintText: 'Enter new name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddStockDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 16,
            left: 16,
            right: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Stock',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search by symbol or name',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Add'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showStockOptions(BuildContext context, Stock stock) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('View Details'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove from Watchlist'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmRemoveStock(context, stock.symbol);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmRemoveStock(BuildContext context, String symbol) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove Stock'),
          content: Text('Remove $symbol from watchlist?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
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