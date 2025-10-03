import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class SystemLogsPage extends StatelessWidget {
  const SystemLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Logs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing logs...')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Downloading logs...')),
              );
            },
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            ResponsiveSectionHeader(
              title: 'System Logs',
              subtitle: 'Monitor system activities and errors',
            ),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildFilterChip('All', true),
                  _buildFilterChip('Errors', false),
                  _buildFilterChip('Warnings', false),
                  _buildFilterChip('Info', false),
                  _buildFilterChip('Debug', false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 20,
                itemBuilder: (context, index) {
                  final logTypes = ['ERROR', 'WARNING', 'INFO', 'DEBUG'];
                  final messages = [
                    'Failed to connect to database',
                    'User authentication successful',
                    'System backup completed',
                    'Memory usage at 85%',
                    'New user registration',
                    'API request timeout',
                    'Cache cleared successfully',
                    'Email notification sent',
                  ];
                  
                  final logType = logTypes[index % logTypes.length];
                  final message = messages[index % messages.length];
                  final timestamp = DateTime.now().subtract(Duration(minutes: index * 5));
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getLogTypeColor(logType).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          logType,
                          style: TextStyle(
                            color: _getLogTypeColor(logType),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        message,
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: Text(
                        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')} - ${timestamp.day}/${timestamp.month}/${timestamp.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert, size: 16),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Log details feature coming soon')),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          // Handle filter selection
        },
      ),
    );
  }

  Color _getLogTypeColor(String logType) {
    switch (logType) {
      case 'ERROR':
        return Colors.red;
      case 'WARNING':
        return Colors.orange;
      case 'INFO':
        return Colors.blue;
      case 'DEBUG':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
