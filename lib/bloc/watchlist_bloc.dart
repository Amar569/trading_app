import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:trading_app/bloc/watchlist_event.dart';
import 'package:trading_app/bloc/watchlist_state.dart';
import 'package:trading_app/models/stock.dart';
import 'package:trading_app/models/watchlist.dart';
import 'package:trading_app/repositories/watchlist_repository.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository repository;
  StreamSubscription? _priceUpdateSubscription;
  String _currentWatchlistId = 'watchlist_1';

  WatchlistBloc({required this.repository}) : super(WatchlistInitial()) {
    on<LoadWatchlists>(_onLoadWatchlists);
    on<SelectWatchlist>(_onSelectWatchlist);
    on<LoadWatchlistStocks>(_onLoadWatchlistStocks);
    on<ReorderStocks>(_onReorderStocks);
    on<AddStock>(_onAddStock);
    on<RemoveStock>(_onRemoveStock);
    on<UpdateStockPrice>(_onUpdateStockPrice);
    on<EditWatchlist>(_onEditWatchlist);
    on<SortWatchlist>(_onSortWatchlist);
  }

  Future<void> _onLoadWatchlists(
    LoadWatchlists event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(WatchlistLoading());
    try {
      final watchlists = await repository.getWatchlists();
      emit(WatchlistsLoaded(
        watchlists: watchlists,
        selectedWatchlistId: _currentWatchlistId,
      ));
      
      // Load stocks for selected watchlist
      add(LoadWatchlistStocks(_currentWatchlistId));
    } catch (e) {
      emit(WatchlistError('Failed to load watchlists: ${e.toString()}'));
    }
  }

  Future<void> _onSelectWatchlist(
    SelectWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    _currentWatchlistId = event.watchlistId;
    
    if (state is WatchlistsLoaded) {
      final currentState = state as WatchlistsLoaded;
      emit(currentState.copyWith(selectedWatchlistId: event.watchlistId));
    }
    
    add(LoadWatchlistStocks(event.watchlistId));
  }

  Future<void> _onLoadWatchlistStocks(
    LoadWatchlistStocks event,
    Emitter<WatchlistState> emit,
  ) async {
    try {
      final stocks = await repository.getWatchlistStocks(event.watchlistId);
      emit(WatchlistStocksLoaded(
        stocks: stocks,
        currentWatchlistId: event.watchlistId,
      ));
      
      await _startPriceUpdates(event.watchlistId);
    } catch (e) {
      emit(WatchlistError('Failed to load stocks: ${e.toString()}'));
    }
  }

  Future<void> _onReorderStocks(
    ReorderStocks event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistStocksLoaded) {
      final currentState = state as WatchlistStocksLoaded;
      final updatedStocks = List<Stock>.from(currentState.stocks);
      
      final stock = updatedStocks.removeAt(event.oldIndex);
      updatedStocks.insert(event.newIndex, stock);
      
      emit(currentState.copyWith(
        stocks: updatedStocks,
        isReordering: true,
      ));
      
      await repository.saveWatchlistOrder(
        currentState.currentWatchlistId,
        updatedStocks,
      );
      
      emit(currentState.copyWith(
        stocks: updatedStocks,
        isReordering: false,
      ));
    }
  }

  Future<void> _onAddStock(
    AddStock event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistStocksLoaded) {
      final currentState = state as WatchlistStocksLoaded;
      final updatedStocks = List<Stock>.from(currentState.stocks)..add(event.stock);
      
      emit(currentState.copyWith(stocks: updatedStocks));
      await repository.addStockToWatchlist(event.watchlistId, event.stock);
    }
  }

  Future<void> _onRemoveStock(
    RemoveStock event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistStocksLoaded) {
      final currentState = state as WatchlistStocksLoaded;
      final updatedStocks = currentState.stocks
          .where((stock) => stock.symbol != event.symbol)
          .toList();
      
      emit(currentState.copyWith(stocks: updatedStocks));
      await repository.removeStockFromWatchlist(event.watchlistId, event.symbol);
    }
  }

  Future<void> _onUpdateStockPrice(
    UpdateStockPrice event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistStocksLoaded) {
      final currentState = state as WatchlistStocksLoaded;
      final updatedStocks = currentState.stocks.map((stock) {
        if (stock.symbol == event.symbol) {
          return stock.copyWith(
            currentPrice: event.newPrice,
            change: event.change,
            changePercent: event.changePercent,
          );
        }
        return stock;
      }).toList();
      
      emit(currentState.copyWith(stocks: updatedStocks));
    }
  }

  Future<void> _onEditWatchlist(
    EditWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistsLoaded) {
      final currentState = state as WatchlistsLoaded;
      final updatedWatchlists = currentState.watchlists.map((watchlist) {
        if (watchlist.id == event.watchlistId) {
          return Watchlist(
            id: watchlist.id,
            name: event.newName,
            isDefault: watchlist.isDefault,
          );
        }
        return watchlist;
      }).toList();
      
      emit(currentState.copyWith(watchlists: updatedWatchlists));
      await repository.updateWatchlistName(event.watchlistId, event.newName);
    }
  }

  Future<void> _onSortWatchlist(
    SortWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistStocksLoaded) {
      final currentState = state as WatchlistStocksLoaded;
      List<Stock> sortedStocks = List.from(currentState.stocks);
      
      switch (event.sortBy) {
        case 'symbol':
          sortedStocks.sort((a, b) => a.symbol.compareTo(b.symbol));
          break;
        case 'price':
          sortedStocks.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
          break;
        case 'change':
          sortedStocks.sort((a, b) => b.changePercent.compareTo(a.changePercent));
          break;
        default:
          break;
      }
      
      emit(currentState.copyWith(
        stocks: sortedStocks,
        sortBy: event.sortBy,
      ));
    }
  }

  Future<void> _startPriceUpdates(String watchlistId) async {
    _priceUpdateSubscription?.cancel();
    _priceUpdateSubscription = repository.priceUpdates(watchlistId).listen((update) {
      add(UpdateStockPrice(
        symbol: update.symbol,
        newPrice: update.newPrice,
        change: update.change,
        changePercent: update.changePercent,
      ));
    });
  }

  @override
  Future<void> close() {
    _priceUpdateSubscription?.cancel();
    return super.close();
  }
}