import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Stock extends Equatable {
  final String symbol;
  final String name;
  final String exchange;
  final String instrumentType;
  final double currentPrice;
  final double change;
  final double changePercent;
  final String? expiryDate;
  final String? optionType;
  final double? strikePrice;

  const Stock({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.instrumentType,
    required this.currentPrice,
    required this.change,
    required this.changePercent,
    this.expiryDate,
    this.optionType,
    this.strikePrice,
  });

  Stock copyWith({
    String? symbol,
    String? name,
    String? exchange,
    String? instrumentType,
    double? currentPrice,
    double? change,
    double? changePercent,
    String? expiryDate,
    String? optionType,
    double? strikePrice,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      exchange: exchange ?? this.exchange,
      instrumentType: instrumentType ?? this.instrumentType,
      currentPrice: currentPrice ?? this.currentPrice,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      expiryDate: expiryDate ?? this.expiryDate,
      optionType: optionType ?? this.optionType,
      strikePrice: strikePrice ?? this.strikePrice,
    );
  }

  Color get changeColor => change >= 0 ? Colors.green : Colors.red;
  String get changeSymbol => change >= 0 ? '+' : '';
  
  String get formattedChange {
    return '$changeSymbol${change.toStringAsFixed(2)} (${changePercent.toStringAsFixed(2)}%)';
  }

  String get formattedPrice {
    if (instrumentType == 'EQ') {
      return currentPrice >= 1000 
          ? currentPrice.toStringAsFixed(2) 
          : currentPrice.toStringAsFixed(2);
    }
    return currentPrice.toStringAsFixed(2);
  }

  @override
  List<Object?> get props => [
    symbol, name, exchange, instrumentType, currentPrice, 
    change, changePercent, expiryDate, optionType, strikePrice
  ];
}