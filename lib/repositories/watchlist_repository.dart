import 'dart:async';
import 'package:trading_app/models/stock.dart';
import 'package:trading_app/models/watchlist.dart';

class PriceUpdate {
  final String symbol;
  final double newPrice;
  final double change;
  final double changePercent;

  PriceUpdate({
    required this.symbol,
    required this.newPrice,
    required this.change,
    required this.changePercent,
  });
}

class WatchlistRepository {
  static const List<Watchlist> _defaultWatchlists = [
  Watchlist(id: 'watchlist_1', name: 'Watchlist 1', isDefault: true),
  Watchlist(id: 'watchlist_2', name: 'Watchlist 5'),
  Watchlist(id: 'watchlist_3', name: 'Watchlist 6'),
 ];

  final Map<String, List<Stock>> _watchlistStocks = {
    'watchlist_1': [
      Stock(
        symbol: 'RELIANCE',
        name: 'RELIANCE',
        exchange: 'NSE',
        instrumentType: 'EQ',
        currentPrice: 1374.10,
        change: -4.40,
        changePercent: -0.32,
      ),
      Stock(
        symbol: 'HDFCBANK',
        name: 'HDFCBANK',
        exchange: 'NSE',
        instrumentType: 'EQ',
        currentPrice: 966.95,
        change: 0.95,
        changePercent: 0.10,
      ),
      Stock(
        symbol: 'ASIANPAINT',
        name: 'ASIANPAINT',
        exchange: 'NSE',
        instrumentType: 'EQ',
        currentPrice: 2537.40,
        change: 6.60,
        changePercent: 0.26,
      ),
      Stock(
        symbol: 'NIFTY IT',
        name: 'NIFTY IT',
        exchange: 'IDX',
        instrumentType: 'IDX',
        currentPrice: 35185.65,
        change: 875.21,
        changePercent: 2.55,
      ),
      Stock(
        symbol: 'RELIANCE SEP 1880 CE',
        name: 'Reliance Sep 1880 CE',
        exchange: 'NSE',
        instrumentType: 'Option',
        currentPrice: 0.00,
        change: 0.00,
        changePercent: 0.00,
        expiryDate: 'SEP',
        optionType: 'CE',
        strikePrice: 1880,
      ),
      Stock(
        symbol: 'RELIANCE SEP 1370 PE',
        name: 'Reliance Sep 1370 PE',
        exchange: 'NSE',
        instrumentType: 'Option',
        currentPrice: 19.20,
        change: 1.00,
        changePercent: 5.49,
        expiryDate: 'SEP',
        optionType: 'PE',
        strikePrice: 1370,
      ),
      Stock(
        symbol: 'MRF',
        name: 'MRF',
        exchange: 'NSE',
        instrumentType: 'EQ',
        currentPrice: 147625.00,
        change: 550.00,
        changePercent: 0.37,
      ),
      Stock(
        symbol: 'MRF',
        name: 'MRF',
        exchange: 'BSE',
        instrumentType: 'EQ',
        currentPrice: 147439.45,
        change: 463.80,
        changePercent: 0.32,
      ),
    ],
    'watchlist_2': [],
    'watchlist_3': [],
  };

  Future<List<Watchlist>> getWatchlists() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _defaultWatchlists;
  }

  Future<List<Stock>> getWatchlistStocks(String watchlistId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _watchlistStocks[watchlistId] ?? [];
  }

  Future<void> saveWatchlistOrder(String watchlistId, List<Stock> stocks) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _watchlistStocks[watchlistId] = stocks;
  }

  Future<void> addStockToWatchlist(String watchlistId, Stock stock) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_watchlistStocks.containsKey(watchlistId)) {
      _watchlistStocks[watchlistId]!.add(stock);
    }
  }

  Future<void> removeStockFromWatchlist(String watchlistId, String symbol) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_watchlistStocks.containsKey(watchlistId)) {
      _watchlistStocks[watchlistId]!
          .removeWhere((stock) => stock.symbol == symbol);
    }
  }

  Future<void> updateWatchlistName(String watchlistId, String newName) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Update in your backend/storage
  }

  Stream<PriceUpdate> priceUpdates(String watchlistId) async* {
    int updateCount = 0;
    while (updateCount < 50) {
      await Future.delayed(const Duration(seconds: 3));
      final stocks = _watchlistStocks[watchlistId] ?? [];
      for (var stock in stocks) {
        final randomPercent = (DateTime.now().millisecondsSinceEpoch % 2000) / 10000;
        final variation = (randomPercent - 0.1);
        final priceChange = stock.currentPrice * variation;
        final percentChange = (priceChange / stock.currentPrice) * 100;
        
        yield PriceUpdate(
          symbol: stock.symbol,
          newPrice: stock.currentPrice + priceChange,
          change: priceChange,
          changePercent: percentChange,
        );
      }
      updateCount++;
    }
  }
}