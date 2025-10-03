import 'package:flutter/material.dart';

class TaskKanbanPage extends StatefulWidget {
  const TaskKanbanPage({super.key});

  @override
  State<TaskKanbanPage> createState() => _TaskKanbanPageState();
}

class _TaskKanbanPageState extends State<TaskKanbanPage> {
  final Map<String, List<Map<String, dynamic>>> _columns = {
    'todo': [
      {
        'id': '1',
        'title': 'Fix login bug',
        'description': 'Resolve authentication issue on mobile',
        'priority': 'high',
        'assignee': 'John Doe',
        'dueDate': '2024-03-20',
      },
      {
        'id': '2',
        'title': 'Write documentation',
        'description': 'Create API documentation',
        'priority': 'medium',
        'assignee': 'Jane Smith',
        'dueDate': '2024-03-30',
      },
    ],
    'in_progress': [
      {
        'id': '3',
        'title': 'Update user interface',
        'description': 'Redesign dashboard layout',
        'priority': 'high',
        'assignee': 'Mike Johnson',
        'dueDate': '2024-03-25',
      },
    ],
    'review': [
      {
        'id': '4',
        'title': 'Database optimization',
        'description': 'Improve query performance',
        'priority': 'medium',
        'assignee': 'Sarah Wilson',
        'dueDate': '2024-03-22',
      },
    ],
    'done': [
      {
        'id': '5',
        'title': 'Code review',
        'description': 'Review team pull requests',
        'priority': 'low',
        'assignee': 'Tom Brown',
        'dueDate': null,
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Board'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add task coming soon!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumn('To Do', 'todo', Colors.grey),
            const SizedBox(width: 16),
            _buildColumn('In Progress', 'in_progress', Colors.blue),
            const SizedBox(width: 16),
            _buildColumn('Review', 'review', Colors.orange),
            const SizedBox(width: 16),
            _buildColumn('Done', 'done', Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildColumn(String title, String columnId, Color color) {
    final tasks = _columns[columnId] ?? [];

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tasks.length.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tasks List
          Expanded(
            child: DragTarget<Map<String, dynamic>>(
              onAcceptWithDetails: (details) {
                final task = details.data;
                setState(() {
                  // Remove from old column
                  _columns.forEach((key, value) {
                    value.removeWhere((t) => t['id'] == task['id']);
                  });
                  // Add to new column
                  _columns[columnId]!.add(task);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Task moved to $title')),
                );
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _buildTaskCard(task);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    Color priorityColor;
    switch (task['priority']) {
      case 'high':
        priorityColor = Colors.red;
        break;
      case 'medium':
        priorityColor = Colors.orange;
        break;
      case 'low':
        priorityColor = Colors.green;
        break;
      default:
        priorityColor = Colors.grey;
    }

    return Draggable<Map<String, dynamic>>(
      data: task,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            task['title'],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.5,
        child: _buildTaskCardContent(task, priorityColor),
      ),
      child: _buildTaskCardContent(task, priorityColor),
    );
  }

  Widget _buildTaskCardContent(Map<String, dynamic> task, Color priorityColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task['description'],
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 10,
                  child: Text(
                    task['assignee'][0],
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task['assignee'],
                    style: const TextStyle(fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (task['dueDate'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 12,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    task['dueDate'],
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
