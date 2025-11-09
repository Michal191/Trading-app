// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Trade _$TradeFromJson(Map<String, dynamic> json) => Trade(
      id: json['id'] as String,
      botAccountId: json['bot_account_id'] as String,
      symbol: json['symbol'] as String,
      type: $enumDecode(_$TradeTypeEnumMap, json['type']),
      openPrice: (json['open_price'] as num).toDouble(),
      closePrice: (json['close_price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      openTime: DateTime.parse(json['open_time'] as String),
      closeTime: DateTime.parse(json['close_time'] as String),
      profitLoss: (json['profit_loss'] as num).toDouble(),
      profitLossPercentage: (json['profit_loss_percentage'] as num).toDouble(),
    );

Map<String, dynamic> _$TradeToJson(Trade instance) => <String, dynamic>{
      'id': instance.id,
      'bot_account_id': instance.botAccountId,
      'symbol': instance.symbol,
      'type': _$TradeTypeEnumMap[instance.type]!,
      'open_price': instance.openPrice,
      'close_price': instance.closePrice,
      'quantity': instance.quantity,
      'open_time': instance.openTime.toIso8601String(),
      'close_time': instance.closeTime.toIso8601String(),
      'profit_loss': instance.profitLoss,
      'profit_loss_percentage': instance.profitLossPercentage,
    };

const _$TradeTypeEnumMap = {
  TradeType.buy: 'buy',
  TradeType.sell: 'sell',
};
