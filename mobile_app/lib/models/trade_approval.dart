import 'package:json_annotation/json_annotation.dart';

part 'trade_approval.g.dart';

enum ApprovalStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('rejected')
  rejected,
}

@JsonSerializable()
class TradeApproval {
  final String id;
  final String botAccountId;
  final String symbol;
  final String tradeType;
  final double price;
  final double quantity;
  final DateTime requestTime;
  final ApprovalStatus status;
  final String? reason;

  TradeApproval({
    required this.id,
    required this.botAccountId,
    required this.symbol,
    required this.tradeType,
    required this.price,
    required this.quantity,
    required this.requestTime,
    required this.status,
    this.reason,
  });

  factory TradeApproval.fromJson(Map<String, dynamic> json) =>
      _$TradeApprovalFromJson(json);

  Map<String, dynamic> toJson() => _$TradeApprovalToJson(this);
}
