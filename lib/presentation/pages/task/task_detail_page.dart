import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';

class TaskDetailPage extends StatelessWidget {
  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    final task = _getMockTask(taskId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/tasks/$taskId/edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['title'],
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatusChip(task['status']),
                        const SizedBox(width: 8),
                        _buildPriorityChip(task['priority']),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Task Details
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
                    Text(task['description']),
                    const SizedBox(height: 16),
                    _buildDetailRow('Project', task['project']),
                    _buildDetailRow('Assignee', task['assignee']),
                    _buildDetailRow('Due Date', task['dueDate'] ?? 'Not set'),
                    _buildDetailRow('Created', task['createdDate']),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Comments Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comments',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...task['comments'].map<Widget>((comment) => _buildComment(comment)),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Add a comment...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Comment added!')),
                            );
                          },
                        ),
                      ),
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
                    text: 'Edit Task',
                    onPressed: () => context.push('/tasks/$taskId/edit'),
                    icon: Icons.edit,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: _getActionButtonText(task['status']),
                    onPressed: () => _handleStatusChange(context, task['status']),
                    outlined: true,
                    icon: _getActionButtonIcon(task['status']),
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
      case 'done':
        color = Colors.green;
        break;
      case 'in_progress':
        color = Colors.blue;
        break;
      case 'todo':
        color = Colors.grey;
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

  Widget _buildComment(Map<String, dynamic> comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            child: Text(comment['author'][0]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment['author'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment['time'],
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(comment['text']),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getActionButtonText(String status) {
    switch (status) {
      case 'todo':
        return 'Start Task';
      case 'in_progress':
        return 'Complete';
      case 'done':
        return 'Reopen';
      default:
        return 'Update';
    }
  }

  IconData _getActionButtonIcon(String status) {
    switch (status) {
      case 'todo':
        return Icons.play_arrow;
      case 'in_progress':
        return Icons.check;
      case 'done':
        return Icons.refresh;
      default:
        return Icons.update;
    }
  }

  void _handleStatusChange(BuildContext context, String currentStatus) {
    String newStatus;
    switch (currentStatus) {
      case 'todo':
        newStatus = 'in_progress';
        break;
      case 'in_progress':
        newStatus = 'done';
        break;
      case 'done':
        newStatus = 'todo';
        break;
      default:
        newStatus = 'todo';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task status updated to $newStatus')),
    );
  }

  Map<String, dynamic> _getMockTask(String id) {
    final tasks = {
      '1': {
        'title': 'Update user interface',
        'description': 'Redesign the dashboard with new color scheme and improved layout. This includes updating all components to match the new design system and ensuring responsive behavior across all devices.',
        'status': 'in_progress',
        'priority': 'high',
        'project': 'Mobile App Redesign',
        'assignee': 'John Doe',
        'dueDate': '2024-03-25',
        'createdDate': '2024-03-15',
        'comments': [
          {
            'author': 'Jane Smith',
            'text': 'Great progress on this! The new color scheme looks much better.',
            'time': '2 hours ago',
          },
          {
            'author': 'Mike Johnson',
            'text': 'Should we also update the mobile version?',
            'time': '1 day ago',
          },
        ],
      },
    };

    return tasks[id] ?? {
      'title': 'Unknown Task',
      'description': 'Task not found',
      'status': 'todo',
      'priority': 'low',
      'project': 'Unknown',
      'assignee': 'Unknown',
      'dueDate': null,
      'createdDate': 'Unknown',
      'comments': [],
    };
  }
}
