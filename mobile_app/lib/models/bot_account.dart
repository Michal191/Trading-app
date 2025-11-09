import 'package:json_annotation/json_annotation.dart';

part 'bot_account.g.dart';

enum TradingStyle {
  @JsonValue('aggressive')
  aggressive,
  @JsonValue('passive')
  passive,
}

enum BrokerType {
  @JsonValue('binance')
  binance,
  @JsonValue('oanda')
  oanda,
  @JsonValue('other')
  other,
}

@JsonSerializable()
class BotAccount {
  final String id;
  final String name;
  final BrokerType broker;
  final TradingStyle tradingStyle;
  final double lossLimitPercentage;
  final bool requiresApproval;
  final double accountBalance;
  final double initialBalance;
  final bool isActive;

  BotAccount({
    required this.id,
    required this.name,
    required this.broker,
    required this.tradingStyle,
    required this.lossLimitPercentage,
    required this.requiresApproval,
    required this.accountBalance,
    required this.initialBalance,
    required this.isActive,
  });

  factory BotAccount.fromJson(Map<String, dynamic> json) =>
      _$BotAccountFromJson(json);

  Map<String, dynamic> toJson() => _$BotAccountToJson(this);

  double get profitLoss => accountBalance - initialBalance;
  double get profitLossPercentage =>
      ((accountBalance - initialBalance) / initialBalance) * 100;

  BotAccount copyWith({
    String? id,
    String? name,
    BrokerType? broker,
    TradingStyle? tradingStyle,
    double? lossLimitPercentage,
    bool? requiresApproval,
    double? accountBalance,
    double? initialBalance,
    bool? isActive,
  }) {
    return BotAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      broker: broker ?? this.broker,
      tradingStyle: tradingStyle ?? this.tradingStyle,
      lossLimitPercentage: lossLimitPercentage ?? this.lossLimitPercentage,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      accountBalance: accountBalance ?? this.accountBalance,
      initialBalance: initialBalance ?? this.initialBalance,
      isActive: isActive ?? this.isActive,
    );
  }
}
