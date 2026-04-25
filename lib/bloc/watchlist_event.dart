import 'package:equatable/equatable.dart';
import 'package:trading_app/models/stock.dart';
import 'package:trading_app/models/stock.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

class LoadWatchlists extends WatchlistEvent {}

class SelectWatchlist extends WatchlistEvent {
  final String watchlistId;

  const SelectWatchlist(this.watchlistId);

  @override
  List<Object?> get props => [watchlistId];
}

class LoadWatchlistStocks extends WatchlistEvent {
  final String watchlistId;

  const LoadWatchlistStocks(this.watchlistId);

  @override
  List<Object?> get props => [watchlistId];
}

class ReorderStocks extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderStocks({
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class AddStock extends WatchlistEvent {
  final Stock stock;
  final String watchlistId;

  const AddStock(this.stock, this.watchlistId);

  @override
  List<Object?> get props => [stock, watchlistId];
}

class RemoveStock extends WatchlistEvent {
  final String symbol;
  final String watchlistId;

  const RemoveStock(this.symbol, this.watchlistId);

  @override
  List<Object?> get props => [symbol, watchlistId];
}

class UpdateStockPrice extends WatchlistEvent {
  final String symbol;
  final double newPrice;
  final double change;
  final double changePercent;

  const UpdateStockPrice({
    required this.symbol,
    required this.newPrice,
    required this.change,
    required this.changePercent,
  });

  @override
  List<Object?> get props => [symbol, newPrice, change, changePercent];
}

class EditWatchlist extends WatchlistEvent {
  final String watchlistId;
  final String newName;

  const EditWatchlist(this.watchlistId, this.newName);

  @override
  List<Object?> get props => [watchlistId, newName];
}

class SortWatchlist extends WatchlistEvent {
  final String sortBy;

  const SortWatchlist(this.sortBy);

  @override
  List<Object?> get props => [sortBy];
}