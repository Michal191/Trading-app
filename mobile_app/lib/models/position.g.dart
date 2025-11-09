// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'position.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Position _$PositionFromJson(Map<String, dynamic> json) => Position(
      id: json['id'] as String,
      botAccountId: json['bot_account_id'] as String,
      symbol: json['symbol'] as String,
      type: $enumDecode(_$PositionTypeEnumMap, json['type']),
      entryPrice: (json['entry_price'] as num).toDouble(),
      currentPrice: (json['current_price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      openTime: DateTime.parse(json['open_time'] as String),
      unrealizedProfitLoss: (json['unrealized_profit_loss'] as num).toDouble(),
      unrealizedProfitLossPercentage:
          (json['unrealized_profit_loss_percentage'] as num).toDouble(),
    );

Map<String, dynamic> _$PositionToJson(Position instance) => <String, dynamic>{
      'id': instance.id,
      'bot_account_id': instance.botAccountId,
      'symbol': instance.symbol,
      'type': _$PositionTypeEnumMap[instance.type]!,
      'entry_price': instance.entryPrice,
      'current_price': instance.currentPrice,
      'quantity': instance.quantity,
      'open_time': instance.openTime.toIso8601String(),
      'unrealized_profit_loss': instance.unrealizedProfitLoss,
      'unrealized_profit_loss_percentage':
          instance.unrealizedProfitLossPercentage,
    };

const _$PositionTypeEnumMap = {
  PositionType.long: 'long',
  PositionType.short: 'short',
};
