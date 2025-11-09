import 'package:json_annotation/json_annotation.dart';

part 'trade.g.dart';

enum TradeType {
  @JsonValue('buy')
  buy,
  @JsonValue('sell')
  sell,
}

@JsonSerializable()
class Trade {
  final String id;
  final String botAccountId;
  final String symbol;
  final TradeType type;
  final double openPrice;
  final double closePrice;
  final double quantity;
  final DateTime openTime;
  final DateTime closeTime;
  final double profitLoss;
  final double profitLossPercentage;

  Trade({
    required this.id,
    required this.botAccountId,
    required this.symbol,
    required this.type,
    required this.openPrice,
    required this.closePrice,
    required this.quantity,
    required this.openTime,
    required this.closeTime,
    required this.profitLoss,
    required this.profitLossPercentage,
  });

  factory Trade.fromJson(Map<String, dynamic> json) => _$TradeFromJson(json);

  Map<String, dynamic> toJson() => _$TradeToJson(this);

  bool get isProfit => profitLoss > 0;
}
