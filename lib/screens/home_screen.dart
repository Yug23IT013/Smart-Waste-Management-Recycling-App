import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/waste_logging_provider.dart';
import '../models/waste_category.dart';
import 'waste_logging/waste_logging_screen.dart';

/// Home screen displaying logged waste and navigation
class HomeScreen extends StatefulWidget {
  final String userId;

  const HomeScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Waste Management'),
        elevation: 0,
        backgroundColor: Colors.green.shade700,
      ),
      body: Consumer<WasteLoggingProvider>(
        builder: (context, provider, _) {
          final logs = provider.getAllWasteLogs();

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade700, Colors.green.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back!',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total waste logs: ${logs.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // Quick Action Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WasteLoggingScreen(userId: widget.userId),
                          ),
                        ).then((_) {
                          // Refresh the list when coming back from logging
                          setState(() {});
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Log New Waste'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),

                // Waste Logs Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Recent Waste Logs',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (logs.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No waste logs yet',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Start by logging your waste',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index] as Map<String, dynamic>;
                      final category = WasteCategory.values.firstWhere(
                        (c) => c.name == log['category'],
                        orElse: () => WasteCategory.organic,
                      );

                      final timestamp = DateTime.parse(log['timestamp'] as String);
                      final formattedDate =
                          '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: 2,
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Color(category.color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Color(category.color),
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                _getCategoryIcon(category),
                                color: Color(category.color),
                                size: 28,
                              ),
                            ),
                          ),
                          title: Text(
                            category.displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                '${log['quantity']} ${log['unit']}',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          trailing: _buildSyncStatus(log),
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSyncStatus(Map<String, dynamic> log) {
    final isSynced = log['isSynced'] as bool? ?? false;

    if (isSynced) {
      return Tooltip(
        message: 'Synced with server',
        child: Icon(Icons.cloud_done, color: Colors.green.shade700),
      );
    } else {
      return Tooltip(
        message: 'Waiting to sync',
        child: Icon(Icons.cloud_queue, color: Colors.orange.shade700),
      );
    }
  }

  IconData _getCategoryIcon(WasteCategory category) {
    switch (category) {
      case WasteCategory.organic:
        return Icons.eco;
      case WasteCategory.plastic:
        return Icons.water_drop;
      case WasteCategory.eWaste:
        return Icons.devices;
      case WasteCategory.paper:
        return Icons.newspaper;
      case WasteCategory.metal:
        return Icons.miscellaneous_services;
      case WasteCategory.glass:
        return Icons.diamond;
      case WasteCategory.hazardous:
        return Icons.warning;
    }
  }
}
