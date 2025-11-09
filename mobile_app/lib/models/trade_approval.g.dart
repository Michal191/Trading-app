// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_approval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TradeApproval _$TradeApprovalFromJson(Map<String, dynamic> json) =>
    TradeApproval(
      id: json['id'] as String,
      botAccountId: json['bot_account_id'] as String,
      symbol: json['symbol'] as String,
      tradeType: json['trade_type'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      requestTime: DateTime.parse(json['request_time'] as String),
      status: $enumDecode(_$ApprovalStatusEnumMap, json['status']),
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$TradeApprovalToJson(TradeApproval instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bot_account_id': instance.botAccountId,
      'symbol': instance.symbol,
      'trade_type': instance.tradeType,
      'price': instance.price,
      'quantity': instance.quantity,
      'request_time': instance.requestTime.toIso8601String(),
      'status': _$ApprovalStatusEnumMap[instance.status]!,
      'reason': instance.reason,
    };

const _$ApprovalStatusEnumMap = {
  ApprovalStatus.pending: 'pending',
  ApprovalStatus.approved: 'approved',
  ApprovalStatus.rejected: 'rejected',
};
