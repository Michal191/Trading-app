import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bot_account.dart';
import '../models/trade.dart';
import '../models/position.dart';
import '../models/trade_approval.dart';

class ApiService {
  // Change this to your actual backend URL
  // For local testing: 'http://10.0.2.2:8000' (Android emulator)
  // For device: 'http://YOUR_IP:8000'
  String _baseUrl = 'http://10.0.2.2:8000/api';

  Future<void> setBaseUrl(String url) async {
    _baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_base_url', url);
  }

  Future<void> loadBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString('api_base_url');
    if (savedUrl != null) {
      _baseUrl = savedUrl;
    }
  }

  Future<http.Response> _get(String endpoint) async {
    final url = Uri.parse('$_baseUrl$endpoint');
    return await http.get(url);
  }

  Future<http.Response> _post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$_baseUrl$endpoint');
    return await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );
  }

  Future<http.Response> _put(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$_baseUrl$endpoint');
    return await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );
  }

  // Bot Accounts
  Future<List<BotAccount>> getBotAccounts() async {
    try {
      final response = await _get('/bots');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => BotAccount.fromJson(json)).toList();
      }
      throw Exception('Failed to load bot accounts');
    } catch (e) {
      throw Exception('Error fetching bot accounts: $e');
    }
  }

  Future<BotAccount> getBotAccount(String id) async {
    try {
      final response = await _get('/bots/$id');
      if (response.statusCode == 200) {
        return BotAccount.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to load bot account');
    } catch (e) {
      throw Exception('Error fetching bot account: $e');
    }
  }

  Future<BotAccount> updateTradingStyle(
      String botId, TradingStyle style) async {
    try {
      final response = await _put('/bots/$botId/trading-style', {
        'trading_style': style == TradingStyle.aggressive ? 'aggressive' : 'passive',
      });
      if (response.statusCode == 200) {
        return BotAccount.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to update trading style');
    } catch (e) {
      throw Exception('Error updating trading style: $e');
    }
  }

  Future<BotAccount> updateLossLimit(
      String botId, double lossLimitPercentage) async {
    try {
      final response = await _put('/bots/$botId/loss-limit', {
        'loss_limit_percentage': lossLimitPercentage,
      });
      if (response.statusCode == 200) {
        return BotAccount.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to update loss limit');
    } catch (e) {
      throw Exception('Error updating loss limit: $e');
    }
  }

  // Trades
  Future<List<Trade>> getClosedTrades(String botId) async {
    try {
      final response = await _get('/bots/$botId/trades/closed');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Trade.fromJson(json)).toList();
      }
      throw Exception('Failed to load trades');
    } catch (e) {
      throw Exception('Error fetching trades: $e');
    }
  }

  // Positions
  Future<List<Position>> getOpenPositions(String botId) async {
    try {
      final response = await _get('/bots/$botId/positions/open');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Position.fromJson(json)).toList();
      }
      throw Exception('Failed to load positions');
    } catch (e) {
      throw Exception('Error fetching positions: $e');
    }
  }

  // Trade Approvals
  Future<List<TradeApproval>> getPendingApprovals(String botId) async {
    try {
      final response = await _get('/bots/$botId/approvals/pending');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => TradeApproval.fromJson(json)).toList();
      }
      throw Exception('Failed to load approvals');
    } catch (e) {
      throw Exception('Error fetching approvals: $e');
    }
  }

  Future<void> approveTradeRequest(String approvalId) async {
    try {
      final response = await _post('/approvals/$approvalId/approve', {});
      if (response.statusCode != 200) {
        throw Exception('Failed to approve trade');
      }
    } catch (e) {
      throw Exception('Error approving trade: $e');
    }
  }

  Future<void> rejectTradeRequest(String approvalId) async {
    try {
      final response = await _post('/approvals/$approvalId/reject', {});
      if (response.statusCode != 200) {
        throw Exception('Failed to reject trade');
      }
    } catch (e) {
      throw Exception('Error rejecting trade: $e');
    }
  }

  // Register FCM token for push notifications
  Future<void> registerFcmToken(String token) async {
    try {
      await _post('/notifications/register', {'fcm_token': token});
    } catch (e) {
      throw Exception('Error registering FCM token: $e');
    }
  }
}
