import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 20,
        itemBuilder: (context, index) {
          final activities = [
            {
              'title': 'Task completed: API Integration',
              'subtitle': 'Project: Mobile App Backend',
              'time': '2h ago',
              'icon': Icons.check_circle,
              'color': AppTheme.accentGreen,
            },
            {
              'title': 'Leave request submitted',
              'subtitle': 'Vacation: Dec 24-26',
              'time': '1 day ago',
              'icon': Icons.calendar_today,
              'color': AppTheme.accentOrange,
            },
            {
              'title': 'Attended team meeting',
              'subtitle': 'Sprint planning session',
              'time': '2 days ago',
              'icon': Icons.group,
              'color': AppTheme.primaryBlue,
            },
            {
              'title': 'Timesheet submitted',
              'subtitle': 'Week ending Dec 15',
              'time': '3 days ago',
              'icon': Icons.access_time,
              'color': AppTheme.neutralGray,
            },
          ];
          
          final activity = activities[index % activities.length];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (activity['color'] as Color).withValues(alpha: 0.1),
                child: Icon(
                  activity['icon'] as IconData,
                  color: activity['color'] as Color,
                  size: 20,
                ),
              ),
              title: Text(activity['title'] as String),
              subtitle: Text(activity['subtitle'] as String),
              trailing: Text(
                activity['time'] as String,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          );
        },
      ),
    );
  }
}
