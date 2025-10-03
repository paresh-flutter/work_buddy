import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';

class QuickActions extends StatelessWidget {
  final User user;

  const QuickActions({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: _buildQuickActionItems(context),
        ),
      ],
    );
  }

  List<Widget> _buildQuickActionItems(BuildContext context) {
    List<Widget> actions = [
      _buildActionCard(
        context,
        icon: Icons.access_time,
        title: 'Check In/Out',
        subtitle: 'Mark attendance',
        color: Colors.green,
        onTap: () => context.push('/attendance'),
      ),
      _buildActionCard(
        context,
        icon: Icons.task_alt,
        title: 'My Tasks',
        subtitle: 'View & manage',
        color: Colors.blue,
        onTap: () => context.push('/tasks'),
      ),
      _buildActionCard(
        context,
        icon: Icons.calendar_today,
        title: 'Apply Leave',
        subtitle: 'Request time off',
        color: Colors.orange,
        onTap: () => context.push('/leaves/apply'),
      ),
      _buildActionCard(
        context,
        icon: Icons.chat,
        title: 'Team Chat',
        subtitle: 'Communicate',
        color: Colors.purple,
        onTap: () => context.push('/chat'),
      ),
    ];

    // Add admin/manager specific actions
    if (user.isAdmin || user.isManager) {
      actions.addAll([
        _buildActionCard(
          context,
          icon: Icons.people,
          title: 'Employees',
          subtitle: 'Manage team',
          color: Colors.teal,
          onTap: () => context.push('/employees'),
        ),
        _buildActionCard(
          context,
          icon: Icons.folder,
          title: 'Projects',
          subtitle: 'Manage projects',
          color: Colors.indigo,
          onTap: () => context.push('/projects'),
        ),
      ]);
    }

    if (user.isAdmin) {
      actions.add(
        _buildActionCard(
          context,
          icon: Icons.analytics,
          title: 'Analytics',
          subtitle: 'View reports',
          color: Colors.red,
          onTap: () => context.push('/analytics'),
        ),
      );
    }

    return actions;
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
