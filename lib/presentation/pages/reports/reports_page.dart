import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Reports'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            ResponsiveSectionHeader(
              title: 'System Reports',
              subtitle: 'Generate and view system reports',
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: ResponsiveUtils.getGridColumns(context, mobile: 1, tablet: 2, desktop: 3),
                childAspectRatio: 2.5,
                children: [
                  _buildReportCard(
                    context,
                    'Employee Report',
                    'View employee statistics and performance',
                    Icons.people,
                    Colors.blue,
                  ),
                  _buildReportCard(
                    context,
                    'Attendance Report',
                    'Track attendance patterns and trends',
                    Icons.access_time,
                    Colors.green,
                  ),
                  _buildReportCard(
                    context,
                    'Leave Report',
                    'Analyze leave requests and approvals',
                    Icons.calendar_today,
                    Colors.orange,
                  ),
                  _buildReportCard(
                    context,
                    'Project Report',
                    'Monitor project progress and completion',
                    Icons.work,
                    Colors.purple,
                  ),
                  _buildReportCard(
                    context,
                    'Financial Report',
                    'Review financial metrics and budgets',
                    Icons.attach_money,
                    Colors.teal,
                  ),
                  _buildReportCard(
                    context,
                    'System Usage Report',
                    'Analyze system usage and performance',
                    Icons.analytics,
                    Colors.red,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, String title, String subtitle, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title feature coming soon')),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
