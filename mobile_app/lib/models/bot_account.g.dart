// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotAccount _$BotAccountFromJson(Map<String, dynamic> json) => BotAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      broker: $enumDecode(_$BrokerTypeEnumMap, json['broker']),
      tradingStyle:
          $enumDecode(_$TradingStyleEnumMap, json['trading_style']),
      lossLimitPercentage: (json['loss_limit_percentage'] as num).toDouble(),
      requiresApproval: json['requires_approval'] as bool,
      accountBalance: (json['account_balance'] as num).toDouble(),
      initialBalance: (json['initial_balance'] as num).toDouble(),
      isActive: json['is_active'] as bool,
    );

Map<String, dynamic> _$BotAccountToJson(BotAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'broker': _$BrokerTypeEnumMap[instance.broker]!,
      'trading_style': _$TradingStyleEnumMap[instance.tradingStyle]!,
      'loss_limit_percentage': instance.lossLimitPercentage,
      'requires_approval': instance.requiresApproval,
      'account_balance': instance.accountBalance,
      'initial_balance': instance.initialBalance,
      'is_active': instance.isActive,
    };

const _$BrokerTypeEnumMap = {
  BrokerType.binance: 'binance',
  BrokerType.oanda: 'oanda',
  BrokerType.other: 'other',
};

const _$TradingStyleEnumMap = {
  TradingStyle.aggressive: 'aggressive',
  TradingStyle.passive: 'passive',
};
