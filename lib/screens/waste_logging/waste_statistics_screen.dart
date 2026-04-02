import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/waste_category.dart';
import '../../providers/waste_logging_provider.dart';

/// Screen to view waste statistics and analytics
class WasteStatisticsScreen extends StatefulWidget {
  final String userId;

  const WasteStatisticsScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<WasteStatisticsScreen> createState() => _WasteStatisticsScreenState();
}

class _WasteStatisticsScreenState extends State<WasteStatisticsScreen> {
  int _selectedDays = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste Statistics'),
        elevation: 0,
        backgroundColor: Colors.green.shade700,
      ),
      body: Consumer<WasteLoggingProvider>(
        builder: (context, provider, _) {
          final startDate = DateTime.now().subtract(Duration(days: _selectedDays));
          final stats = provider.getWasteStatistics(
            startDate: startDate,
            userId: widget.userId,
          );

          if (stats == null) {
            return Center(
              child: Text(
                'Unable to load statistics',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Selector
                _buildDateRangeSelector(),
                const SizedBox(height: 24),

                // Total Waste Card
                _buildTotalWasteCard(stats),
                const SizedBox(height: 24),

                // Category Breakdown
                Text(
                  'Breakdown by Category',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (stats.quantityByCategory.isEmpty)
                  Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  )
                else
                  Column(
                    children: stats.quantityByCategory.entries
                        .map((entry) => _buildCategoryBreakdownItem(entry))
                        .toList(),
                  ),
                const SizedBox(height: 24),

                // Summary Stats
                _buildSummaryStats(stats),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time Period',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildDateRangeButton('7 Days', 7),
            const SizedBox(width: 8),
            _buildDateRangeButton('30 Days', 30),
            const SizedBox(width: 8),
            _buildDateRangeButton('90 Days', 90),
          ],
        ),
      ],
    );
  }

  Widget _buildDateRangeButton(String label, int days) {
    final isSelected = _selectedDays == days;
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            _selectedDays = days;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.green.shade700 : Colors.grey.shade300,
          foregroundColor: isSelected ? Colors.white : Colors.black,
        ),
        child: Text(label),
      ),
    );
  }

  Widget _buildTotalWasteCard(dynamic stats) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade600, Colors.green.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Waste Logged',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${stats.totalQuantity.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.totalEntries} entries',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.eco,
                  size: 48,
                  color: Colors.white.withOpacity(0.3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdownItem(MapEntry<String, double> entry) {
    final category = WasteCategory.fromString(entry.key);
    final percentage = 100.0; // You can calculate from total
    final color = category != null ? Color(category.color) : Colors.grey;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        category?.displayName ?? entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${entry.value.toStringAsFixed(2)} kg',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: 0.5, // This would be calculated from total
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(dynamic stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Summary',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildStatCard(
              'Total\nEntries',
              '${stats.totalEntries}',
              Icons.list,
              Colors.blue,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              'Categories',
              '${stats.quantityByCategory.length}',
              Icons.category,
              Colors.orange,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              'Avg/Entry',
              '${(stats.totalEntries > 0 ? stats.totalQuantity / stats.totalEntries : 0).toStringAsFixed(2)} kg',
              Icons.scale,
              Colors.green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
