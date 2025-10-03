import 'package:flutter/material.dart';
import '../../../domain/entities/user.dart';

class RecentActivities extends StatelessWidget {
  final User user;

  const RecentActivities({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activities',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to full activity log
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _getRecentActivities().length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final activity = _getRecentActivities()[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activity['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    activity['icon'],
                    color: activity['color'],
                    size: 20,
                  ),
                ),
                title: Text(
                  activity['title'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(activity['subtitle']),
                trailing: Text(
                  activity['time'],
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getRecentActivities() {
    // Mock data - in real app, this would come from API/database
    List<Map<String, dynamic>> activities = [
      {
        'icon': Icons.task_alt,
        'color': Colors.blue,
        'title': 'Task completed',
        'subtitle': 'Finished "Update user interface"',
        'time': '2 hours ago',
      },
      {
        'icon': Icons.access_time,
        'color': Colors.green,
        'title': 'Checked in',
        'subtitle': 'Started work day',
        'time': '8 hours ago',
      },
      {
        'icon': Icons.calendar_today,
        'color': Colors.orange,
        'title': 'Leave approved',
        'subtitle': 'Vacation leave for next week',
        'time': '1 day ago',
      },
    ];

    // Add role-specific activities
    if (user.isAdmin || user.isManager) {
      activities.addAll([
        {
          'icon': Icons.people,
          'color': Colors.purple,
          'title': 'New team member',
          'subtitle': 'John Doe joined the team',
          'time': '2 days ago',
        },
        {
          'icon': Icons.folder,
          'color': Colors.teal,
          'title': 'Project milestone',
          'subtitle': 'Mobile app project 75% complete',
          'time': '3 days ago',
        },
      ]);
    }

    if (user.isAdmin) {
      activities.add({
        'icon': Icons.analytics,
        'color': Colors.red,
        'title': 'Monthly report',
        'subtitle': 'Generated team performance report',
        'time': '1 week ago',
      });
    }

    return activities.take(5).toList(); // Show only recent 5 activities
  }
}
