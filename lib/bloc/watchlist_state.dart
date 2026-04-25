import 'package:equatable/equatable.dart';
import 'package:trading_app/models/stock.dart';
import 'package:trading_app/models/watchlist.dart';

abstract class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => [];
}

class WatchlistInitial extends WatchlistState {}

class WatchlistLoading extends WatchlistState {}

class WatchlistsLoaded extends WatchlistState {
  final List<Watchlist> watchlists;
  final String selectedWatchlistId;

  const WatchlistsLoaded({
    required this.watchlists,
    required this.selectedWatchlistId,
  });

  WatchlistsLoaded copyWith({
    List<Watchlist>? watchlists,
    String? selectedWatchlistId,
  }) {
    return WatchlistsLoaded(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
    );
  }

  @override
  List<Object?> get props => [watchlists, selectedWatchlistId];
}

class WatchlistStocksLoaded extends WatchlistState {
  final List<Stock> stocks;
  final bool isReordering;
  final String currentWatchlistId;
  final String sortBy;

  const WatchlistStocksLoaded({
    required this.stocks,
    this.isReordering = false,
    required this.currentWatchlistId,
    this.sortBy = 'default',
  });

  WatchlistStocksLoaded copyWith({
    List<Stock>? stocks,
    bool? isReordering,
    String? currentWatchlistId,
    String? sortBy,
  }) {
    return WatchlistStocksLoaded(
      stocks: stocks ?? this.stocks,
      isReordering: isReordering ?? this.isReordering,
      currentWatchlistId: currentWatchlistId ?? this.currentWatchlistId,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  List<Object?> get props => [stocks, isReordering, currentWatchlistId, sortBy];
}

class WatchlistError extends WatchlistState {
  final String message;

  const WatchlistError(this.message);

  @override
  List<Object?> get props => [message];
}