import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/waste_category.dart';
import '../../providers/waste_logging_provider.dart';

/// Screen to view waste logs history
class WasteHistoryScreen extends StatefulWidget {
  final String userId;

  const WasteHistoryScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<WasteHistoryScreen> createState() => _WasteHistoryScreenState();
}

class _WasteHistoryScreenState extends State<WasteHistoryScreen> {
  WasteCategory? _filterCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste History'),
        elevation: 0,
        backgroundColor: Colors.green.shade700,
      ),
      body: Consumer<WasteLoggingProvider>(
        builder: (context, provider, _) {
          final allLogs = provider.getAllWasteLogs();
          
          // Filter logs by user and optionally by category
          final filteredLogs = allLogs.where((log) {
            final matchesUser = log.userId == widget.userId;
            if (_filterCategory != null) {
              return matchesUser && log.category == _filterCategory!.name;
            }
            return matchesUser;
          }).toList();

          // Sort by newest first
          filteredLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return Column(
            children: [
              // Category Filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _buildFilterChip(null, 'All'),
                    ...WasteCategory.values
                        .map((cat) => _buildFilterChip(cat, cat.displayName)),
                  ],
                ),
              ),
              // Logs List
              Expanded(
                child: filteredLogs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No waste logs found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filteredLogs.length,
                        itemBuilder: (context, index) {
                          final log = filteredLogs[index];
                          final category = WasteCategory.fromString(log.category);
                          return _buildLogCard(log, category);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(WasteCategory? category, String label) {
    final isSelected = _filterCategory == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _filterCategory = selected ? category : null;
          });
        },
        backgroundColor: Colors.grey.shade200,
        selectedColor: category != null
            ? Color(category.color).withOpacity(0.3)
            : Colors.green.shade200,
      ),
    );
  }

  Widget _buildLogCard(dynamic log, WasteCategory? category) {
    final color = category != null ? Color(category.color) : Colors.grey;
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getCategoryIcon(category),
            color: color,
          ),
        ),
        title: Text(
          '${log.quantity} ${log.unit} of ${category?.displayName ?? 'Unknown'}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              _formatDateTime(log.timestamp),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            if (log.description != null) ...[
              const SizedBox(height: 4),
              Text(
                log.description!,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (log.isSynced)
              const Icon(Icons.cloud_done, color: Colors.green, size: 20)
            else
              const Icon(Icons.cloud_upload, color: Colors.orange, size: 20),
            const SizedBox(height: 4),
            Text(
              log.isSynced ? 'Synced' : 'Pending',
              style: TextStyle(
                fontSize: 10,
                color: log.isSynced ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
        onTap: () => _showLogDetails(log, category),
      ),
    );
  }

  void _showLogDetails(dynamic log, WasteCategory? category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category?.displayName ?? 'Waste Log'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Category', category?.displayName ?? 'Unknown'),
              _buildDetailRow('Quantity', '${log.quantity} ${log.unit}'),
              _buildDetailRow('Date', _formatDateTime(log.timestamp)),
              if (log.description != null)
                _buildDetailRow('Description', log.description!),
              if (log.location != null)
                _buildDetailRow('Location', log.location!),
              _buildDetailRow('Status', log.isSynced ? 'Synced' : 'Pending'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(WasteCategory? category) {
    if (category == null) return Icons.help;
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
