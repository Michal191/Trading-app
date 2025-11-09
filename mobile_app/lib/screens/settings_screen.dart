import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bot_service.dart';
import '../models/bot_account.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final botService = context.watch<BotService>();
    final selectedBot = botService.selectedBot;

    if (selectedBot == null) {
      return const Center(child: Text('No bot selected'));
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Bot Info Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bot Information',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(height: 24),
                _buildInfoRow('Name', selectedBot.name, context),
                const SizedBox(height: 8),
                _buildInfoRow(
                    'Broker', _getBrokerName(selectedBot.broker), context),
                const SizedBox(height: 8),
                _buildInfoRow(
                  'Status',
                  selectedBot.isActive ? 'Active' : 'Inactive',
                  context,
                  valueColor:
                      selectedBot.isActive ? Colors.green : Colors.orange,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Trading Style Setting
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trading Style',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose how aggressive the bot should be when trading',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const Divider(height: 24),
                RadioListTile<TradingStyle>(
                  title: const Text('Passive'),
                  subtitle:
                      const Text('Conservative approach with lower risk'),
                  value: TradingStyle.passive,
                  groupValue: selectedBot.tradingStyle,
                  onChanged: (value) {
                    if (value != null) {
                      _showTradingStyleConfirmation(
                          context, selectedBot.id, value);
                    }
                  },
                ),
                RadioListTile<TradingStyle>(
                  title: const Text('Aggressive'),
                  subtitle:
                      const Text('More active trading with higher potential'),
                  value: TradingStyle.aggressive,
                  groupValue: selectedBot.tradingStyle,
                  onChanged: (value) {
                    if (value != null) {
                      _showTradingStyleConfirmation(
                          context, selectedBot.id, value);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Loss Limit Setting
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Loss Limit',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Bot will require approval for trades when account loss reaches this percentage',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Limit',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      '${selectedBot.lossLimitPercentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () =>
                      _showLossLimitDialog(context, selectedBot.id),
                  icon: const Icon(Icons.edit),
                  label: const Text('Change Loss Limit'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Approval Status Card
        Card(
          color: selectedBot.requiresApproval
              ? Colors.orange.withOpacity(0.1)
              : Colors.green.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(
                  selectedBot.requiresApproval
                      ? Icons.warning
                      : Icons.check_circle,
                  color: selectedBot.requiresApproval
                      ? Colors.orange
                      : Colors.green,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedBot.requiresApproval
                            ? 'Approval Required'
                            : 'Trading Freely',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: selectedBot.requiresApproval
                                      ? Colors.orange
                                      : Colors.green,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedBot.requiresApproval
                            ? 'Bot has reached loss limit and needs approval for new trades'
                            : 'Bot is trading autonomously',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, BuildContext context,
      {Color? valueColor}) {
    return Row(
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

  Future<void> _showTradingStyleConfirmation(
      BuildContext context, String botId, TradingStyle newStyle) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Trading Style'),
        content: Text(
          'Are you sure you want to change the trading style to ${newStyle == TradingStyle.aggressive ? 'Aggressive' : 'Passive'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      try {
        await context.read<BotService>().updateTradingStyle(botId, newStyle);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Trading style updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating trading style: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showLossLimitDialog(BuildContext context, String botId) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Loss Limit'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter the percentage at which the bot should require approval for new trades:',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Loss Limit (%)',
                  border: OutlineInputBorder(),
                  suffixText: '%',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a value';
                  }
                  final number = double.tryParse(value);
                  if (number == null) {
                    return 'Please enter a valid number';
                  }
                  if (number <= 0 || number > 100) {
                    return 'Please enter a value between 0 and 100';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final value = double.parse(controller.text);
                Navigator.of(context).pop(value);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && context.mounted) {
      try {
        await context.read<BotService>().updateLossLimit(botId, result);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Loss limit updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating loss limit: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
