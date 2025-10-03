import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';

class ProjectDetailPage extends StatelessWidget {
  final String projectId;

  const ProjectDetailPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final project = _getMockProject(projectId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/projects/$projectId/edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project['name'],
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatusChip(project['status']),
                        const SizedBox(width: 8),
                        _buildPriorityChip(project['priority']),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Progress Bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progress',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              '${project['progress']}%',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: project['progress'] / 100,
                          backgroundColor: Colors.grey[300],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Project Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(project['description']),
                    const SizedBox(height: 16),
                    _buildDetailRow('Manager', project['manager']),
                    _buildDetailRow('Team Size', '${project['teamSize']} members'),
                    _buildDetailRow('Start Date', project['startDate']),
                    _buildDetailRow('Due Date', project['dueDate']),
                    _buildDetailRow('Budget', project['budget'] ?? 'Not specified'),
                    _buildDetailRow('Client', project['client'] ?? 'Internal'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Team Members
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Team Members',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...project['teamMembers'].map<Widget>((member) => 
                      _buildTeamMember(member)
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Recent Activities
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Activities',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...project['activities'].map<Widget>((activity) => 
                      _buildActivity(activity)
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Edit Project',
                    onPressed: () => context.push('/projects/$projectId/edit'),
                    icon: Icons.edit,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'View Tasks',
                    onPressed: () => context.push('/tasks?project=$projectId'),
                    outlined: true,
                    icon: Icons.task_alt,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'active':
        color = Colors.green;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      case 'on_hold':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
    switch (priority) {
      case 'high':
        color = Colors.red;
        break;
      case 'medium':
        color = Colors.orange;
        break;
      case 'low':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMember(Map<String, dynamic> member) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            child: Text(member['name'][0]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member['name'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  member['role'],
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivity(Map<String, dynamic> activity) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['description'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  '${activity['user']} • ${activity['time']}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getMockProject(String id) {
    final projects = {
      '1': {
        'name': 'Mobile App Redesign',
        'description': 'Complete redesign of the mobile application with new UI/UX patterns and improved user experience. This includes updating all screens, implementing new design system, and ensuring responsive behavior across all devices.',
        'status': 'active',
        'priority': 'high',
        'progress': 65,
        'manager': 'John Doe',
        'teamSize': 5,
        'startDate': '2024-01-15',
        'dueDate': '2024-04-15',
        'budget': '\$50,000',
        'client': 'Internal',
        'teamMembers': [
          {'name': 'John Doe', 'role': 'Project Manager'},
          {'name': 'Jane Smith', 'role': 'UI/UX Designer'},
          {'name': 'Mike Johnson', 'role': 'Frontend Developer'},
          {'name': 'Sarah Wilson', 'role': 'Backend Developer'},
          {'name': 'Tom Brown', 'role': 'QA Engineer'},
        ],
        'activities': [
          {
            'description': 'Completed user interface mockups for dashboard',
            'user': 'Jane Smith',
            'time': '2 hours ago',
          },
          {
            'description': 'Updated project timeline and milestones',
            'user': 'John Doe',
            'time': '1 day ago',
          },
          {
            'description': 'Fixed authentication flow issues',
            'user': 'Mike Johnson',
            'time': '2 days ago',
          },
        ],
      },
    };

    return projects[id] ?? {
      'name': 'Unknown Project',
      'description': 'Project not found',
      'status': 'active',
      'priority': 'low',
      'progress': 0,
      'manager': 'Unknown',
      'teamSize': 0,
      'startDate': 'Unknown',
      'dueDate': 'Unknown',
      'budget': null,
      'client': null,
      'teamMembers': [],
      'activities': [],
    };
  }
}
