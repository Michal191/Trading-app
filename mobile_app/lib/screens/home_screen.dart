import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bot_service.dart';
import '../models/bot_account.dart';
import 'dashboard_screen.dart';
import 'trades_history_screen.dart';
import 'open_positions_screen.dart';
import 'settings_screen.dart';
import 'approvals_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load bot accounts on startup
    Future.microtask(
      () => context.read<BotService>().initialize(),
    );
  }

  final List<Widget> _screens = [
    const DashboardScreen(),
    const OpenPositionsScreen(),
    const TradesHistoryScreen(),
    const ApprovalsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final botService = context.watch<BotService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trading Bot'),
        actions: [
          // Bot selector dropdown
          if (botService.botAccounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: DropdownButton<String>(
                value: botService.selectedBot?.id,
                dropdownColor: Theme.of(context).colorScheme.surface,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down),
                items: botService.botAccounts.map((BotAccount bot) {
                  return DropdownMenuItem<String>(
                    value: bot.id,
                    child: Row(
                      children: [
                        Icon(
                          _getBrokerIcon(bot.broker),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(bot.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    botService.selectBot(newValue);
                  }
                },
              ),
            ),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => botService.refreshSelectedBot(),
          ),
        ],
      ),
      body: botService.isLoading && botService.botAccounts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : botService.error != null && botService.botAccounts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${botService.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => botService.loadBotAccounts(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Positions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.approval),
            label: 'Approvals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  IconData _getBrokerIcon(BrokerType broker) {
    switch (broker) {
      case BrokerType.binance:
        return Icons.currency_bitcoin;
      case BrokerType.oanda:
        return Icons.show_chart;
      case BrokerType.other:
        return Icons.account_balance;
    }
  }
}
