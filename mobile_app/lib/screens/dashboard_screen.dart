import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/bot_service.dart';
import '../models/bot_account.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final botService = context.watch<BotService>();
    final selectedBot = botService.selectedBot;

    if (selectedBot == null) {
      return const Center(
        child: Text('No bot selected'),
      );
    }

    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final percentFormat = NumberFormat.decimalPercentPattern(decimalDigits: 2);

    return RefreshIndicator(
      onRefresh: () => botService.refreshSelectedBot(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Overview Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Account Overview',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Icon(
                          selectedBot.isActive
                              ? Icons.play_circle
                              : Icons.pause_circle,
                          color: selectedBot.isActive
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Broker',
                      _getBrokerName(selectedBot.broker),
                      context,
                    ),
                    const Divider(),
                    _buildInfoRow(
                      'Trading Style',
                      selectedBot.tradingStyle == TradingStyle.aggressive
                          ? 'Aggressive'
                          : 'Passive',
                      context,
                    ),
                    const Divider(),
                    _buildInfoRow(
                      'Loss Limit',
                      '${selectedBot.lossLimitPercentage.toStringAsFixed(1)}%',
                      context,
                    ),
                    const Divider(),
                    _buildInfoRow(
                      'Requires Approval',
                      selectedBot.requiresApproval ? 'Yes' : 'No',
                      context,
                      valueColor: selectedBot.requiresApproval
                          ? Colors.orange
                          : Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Balance Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Balance',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      currencyFormat.format(selectedBot.accountBalance),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          selectedBot.profitLoss >= 0
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: selectedBot.profitLoss >= 0
                              ? Colors.green
                              : Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${currencyFormat.format(selectedBot.profitLoss.abs())} (${selectedBot.profitLossPercentage.toStringAsFixed(2)}%)',
                          style: TextStyle(
                            color: selectedBot.profitLoss >= 0
                                ? Colors.green
                                : Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Initial: ${currencyFormat.format(selectedBot.initialBalance)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Statistics Cards
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.history, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '${botService.closedTrades.length}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            'Closed Trades',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.trending_up, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '${botService.openPositions.length}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            'Open Positions',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pending Approvals Alert
            if (botService.pendingApprovals.isNotEmpty)
              Card(
                color: Colors.orange.shade900,
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.white),
                  title: const Text(
                    'Pending Approvals',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${botService.pendingApprovals.length} trade(s) waiting for approval',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: const Icon(Icons.arrow_forward, color: Colors.white),
                  onTap: () {
                    // Navigate to approvals tab
                    // This would require passing a callback or using a navigation key
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      String label, String value, BuildContext context,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }

  String _getBrokerName(BrokerType broker) {
    switch (broker) {
      case BrokerType.binance:
        return 'Binance';
      case BrokerType.oanda:
        return 'Oanda';
      case BrokerType.other:
        return 'Other';
    }
  }
}
