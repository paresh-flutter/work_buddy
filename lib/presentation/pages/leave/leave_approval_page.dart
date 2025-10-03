import 'package:flutter/material.dart';
import '../../widgets/common/custom_button.dart';

class LeaveApprovalPage extends StatelessWidget {
  const LeaveApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Approvals'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _getPendingLeaves().length,
        itemBuilder: (context, index) {
          final leave = _getPendingLeaves()[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        child: Text(leave['employeeName'][0]),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              leave['employeeName'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              leave['department'],
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    leave['leaveType'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${leave['startDate']} - ${leave['endDate']}'),
                  Text('${leave['days']} days'),
                  const SizedBox(height: 8),
                  Text('Reason: ${leave['reason']}'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Approve',
                          onPressed: () => _handleApproval(context, leave['id'], true),
                          backgroundColor: Colors.green,
                          height: 36,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Reject',
                          onPressed: () => _handleApproval(context, leave['id'], false),
                          backgroundColor: Colors.red,
                          height: 36,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _getPendingLeaves() {
    return [
      {
        'id': '1',
        'employeeName': 'John Doe',
        'department': 'Engineering',
        'leaveType': 'Vacation',
        'startDate': '2024-04-01',
        'endDate': '2024-04-05',
        'days': 5,
        'reason': 'Family vacation',
      },
      {
        'id': '2',
        'employeeName': 'Jane Smith',
        'department': 'Marketing',
        'leaveType': 'Sick Leave',
        'startDate': '2024-03-25',
        'endDate': '2024-03-26',
        'days': 2,
        'reason': 'Medical appointment',
      },
    ];
  }

  void _handleApproval(BuildContext context, String leaveId, bool approve) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Leave ${approve ? 'approved' : 'rejected'} successfully'),
        backgroundColor: approve ? Colors.green : Colors.red,
      ),
    );
  }
}
