import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';

class LeaveListPage extends StatefulWidget {
  const LeaveListPage({super.key});

  @override
  State<LeaveListPage> createState() => _LeaveListPageState();
}

class _LeaveListPageState extends State<LeaveListPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Management'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Leaves'),
            Tab(text: 'Pending'),
            Tab(text: 'History'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/leaves/apply'),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyLeavesTab(),
          _buildPendingTab(),
          _buildHistoryTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/leaves/apply'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMyLeavesTab() {
    final myLeaves = _getMockLeaves().where((leave) => leave['status'] != 'pending').toList();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: myLeaves.length,
      itemBuilder: (context, index) {
        final leave = myLeaves[index];
        return _buildLeaveCard(leave);
      },
    );
  }

  Widget _buildPendingTab() {
    final pendingLeaves = _getMockLeaves().where((leave) => leave['status'] == 'pending').toList();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingLeaves.length,
      itemBuilder: (context, index) {
        final leave = pendingLeaves[index];
        return _buildLeaveCard(leave, showActions: true);
      },
    );
  }

  Widget _buildHistoryTab() {
    final historyLeaves = _getMockLeaves().where((leave) => 
      leave['status'] == 'approved' || leave['status'] == 'rejected').toList();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: historyLeaves.length,
      itemBuilder: (context, index) {
        final leave = historyLeaves[index];
        return _buildLeaveCard(leave);
      },
    );
  }

  Widget _buildLeaveCard(Map<String, dynamic> leave, {bool showActions = false}) {
    Color statusColor;
    switch (leave['status']) {
      case 'approved':
        statusColor = Colors.green;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      case 'pending':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  leave['type'],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    leave['status'].toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${leave['startDate']} - ${leave['endDate']}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${leave['days']} days',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Reason: ${leave['reason']}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (showActions) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Approve',
                      onPressed: () => _handleLeaveAction(leave['id'], 'approve'),
                      backgroundColor: Colors.green,
                      height: 36,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Reject',
                      onPressed: () => _handleLeaveAction(leave['id'], 'reject'),
                      backgroundColor: Colors.red,
                      height: 36,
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

  List<Map<String, dynamic>> _getMockLeaves() {
    return [
      {
        'id': '1',
        'type': 'Sick Leave',
        'startDate': '2024-03-15',
        'endDate': '2024-03-17',
        'days': 3,
        'reason': 'Medical appointment and recovery',
        'status': 'approved',
      },
      {
        'id': '2',
        'type': 'Vacation',
        'startDate': '2024-04-01',
        'endDate': '2024-04-05',
        'days': 5,
        'reason': 'Family vacation',
        'status': 'pending',
      },
      {
        'id': '3',
        'type': 'Personal Leave',
        'startDate': '2024-02-20',
        'endDate': '2024-02-20',
        'days': 1,
        'reason': 'Personal matters',
        'status': 'approved',
      },
      {
        'id': '4',
        'type': 'Casual Leave',
        'startDate': '2024-01-15',
        'endDate': '2024-01-16',
        'days': 2,
        'reason': 'Family function',
        'status': 'rejected',
      },
    ];
  }

  void _handleLeaveAction(String leaveId, String action) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${action == 'approve' ? 'Approve' : 'Reject'} Leave'),
        content: Text('Are you sure you want to $action this leave request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Leave ${action}d successfully'),
                  backgroundColor: action == 'approve' ? Colors.green : Colors.red,
                ),
              );
            },
            child: Text(action == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
