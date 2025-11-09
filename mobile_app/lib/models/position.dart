import 'package:json_annotation/json_annotation.dart';

part 'position.g.dart';

enum PositionType {
  @JsonValue('long')
  long,
  @JsonValue('short')
  short,
}

@JsonSerializable()
class Position {
  final String id;
  final String botAccountId;
  final String symbol;
  final PositionType type;
  final double entryPrice;
  final double currentPrice;
  final double quantity;
  final DateTime openTime;
  final double unrealizedProfitLoss;
  final double unrealizedProfitLossPercentage;

  Position({
    required this.id,
    required this.botAccountId,
    required this.symbol,
    required this.type,
    required this.entryPrice,
    required this.currentPrice,
    required this.quantity,
    required this.openTime,
    required this.unrealizedProfitLoss,
    required this.unrealizedProfitLossPercentage,
  });

  factory Position.fromJson(Map<String, dynamic> json) =>
      _$PositionFromJson(json);

  Map<String, dynamic> toJson() => _$PositionToJson(this);

  bool get isProfit => unrealizedProfitLoss > 0;
}
