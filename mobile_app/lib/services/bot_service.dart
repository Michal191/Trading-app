import 'package:flutter/foundation.dart';
import '../models/bot_account.dart';
import '../models/trade.dart';
import '../models/position.dart';
import '../models/trade_approval.dart';
import 'api_service.dart';

class BotService extends ChangeNotifier {
  final ApiService apiService;

  List<BotAccount> _botAccounts = [];
  BotAccount? _selectedBot;
  List<Trade> _closedTrades = [];
  List<Position> _openPositions = [];
  List<TradeApproval> _pendingApprovals = [];
  bool _isLoading = false;
  String? _error;

  BotService({required this.apiService});

  // Getters
  List<BotAccount> get botAccounts => _botAccounts;
  BotAccount? get selectedBot => _selectedBot;
  List<Trade> get closedTrades => _closedTrades;
  List<Position> get openPositions => _openPositions;
  List<TradeApproval> get pendingApprovals => _pendingApprovals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize - load all bots
  Future<void> initialize() async {
    await loadBotAccounts();
  }

  // Load all bot accounts
  Future<void> loadBotAccounts() async {
    _setLoading(true);
    _error = null;
    try {
      _botAccounts = await apiService.getBotAccounts();
      if (_botAccounts.isNotEmpty && _selectedBot == null) {
        _selectedBot = _botAccounts.first;
        await _loadBotData(_selectedBot!.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Select a bot
  Future<void> selectBot(String botId) async {
    final bot = _botAccounts.firstWhere((b) => b.id == botId);
    _selectedBot = bot;
    notifyListeners();
    await _loadBotData(botId);
  }

  // Load all data for a specific bot
  Future<void> _loadBotData(String botId) async {
    _setLoading(true);
    try {
      await Future.wait([
        loadClosedTrades(botId),
        loadOpenPositions(botId),
        loadPendingApprovals(botId),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Load closed trades
  Future<void> loadClosedTrades(String botId) async {
    try {
      _closedTrades = await apiService.getClosedTrades(botId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load open positions
  Future<void> loadOpenPositions(String botId) async {
    try {
      _openPositions = await apiService.getOpenPositions(botId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load pending approvals
  Future<void> loadPendingApprovals(String botId) async {
    try {
      _pendingApprovals = await apiService.getPendingApprovals(botId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Update trading style
  Future<void> updateTradingStyle(String botId, TradingStyle style) async {
    _setLoading(true);
    try {
      final updatedBot = await apiService.updateTradingStyle(botId, style);
      _updateBotInList(updatedBot);
      if (_selectedBot?.id == botId) {
        _selectedBot = updatedBot;
      }
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Update loss limit
  Future<void> updateLossLimit(String botId, double lossLimitPercentage) async {
    _setLoading(true);
    try {
      final updatedBot =
          await apiService.updateLossLimit(botId, lossLimitPercentage);
      _updateBotInList(updatedBot);
      if (_selectedBot?.id == botId) {
        _selectedBot = updatedBot;
      }
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Approve trade
  Future<void> approveTrade(String approvalId) async {
    try {
      await apiService.approveTradeRequest(approvalId);
      _pendingApprovals.removeWhere((a) => a.id == approvalId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // Reject trade
  Future<void> rejectTrade(String approvalId) async {
    try {
      await apiService.rejectTradeRequest(approvalId);
      _pendingApprovals.removeWhere((a) => a.id == approvalId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // Refresh all data for selected bot
  Future<void> refreshSelectedBot() async {
    if (_selectedBot != null) {
      await _loadBotData(_selectedBot!.id);
    }
  }

  // Helper methods
  void _updateBotInList(BotAccount updatedBot) {
    final index = _botAccounts.indexWhere((b) => b.id == updatedBot.id);
    if (index != -1) {
      _botAccounts[index] = updatedBot;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
