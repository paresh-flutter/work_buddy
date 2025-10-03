import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';

class EmployeeDetailPage extends StatelessWidget {
  final String employeeId;

  const EmployeeDetailPage({super.key, required this.employeeId});

  @override
  Widget build(BuildContext context) {
    final employee = _getMockEmployee(employeeId);

    return Scaffold(
      appBar: AppBar(
        title: Text(employee['name']),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/employees/$employeeId/edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        employee['name'].split(' ').map((n) => n[0]).join(''),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee['name'],
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${employee['position']} • ${employee['department']}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              employee['status'],
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Contact Information
            _buildSection(
              context,
              'Contact Information',
              [
                _buildInfoRow('Email', employee['email']),
                _buildInfoRow('Phone', employee['phone']),
                _buildInfoRow('Address', employee['address']),
              ],
            ),
            const SizedBox(height: 16),

            // Employment Details
            _buildSection(
              context,
              'Employment Details',
              [
                _buildInfoRow('Employee ID', employee['employeeId']),
                _buildInfoRow('Join Date', employee['joinDate']),
                _buildInfoRow('Manager', employee['manager']),
                _buildInfoRow('Work Location', employee['location']),
              ],
            ),
            const SizedBox(height: 16),

            // Performance Summary
            _buildSection(
              context,
              'Performance Summary',
              [
                _buildInfoRow('Tasks Completed', '45'),
                _buildInfoRow('Attendance Rate', '96%'),
                _buildInfoRow('Projects', '3 Active'),
                _buildInfoRow('Last Review', 'March 2024'),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Edit Profile',
                    onPressed: () => context.push('/employees/$employeeId/edit'),
                    icon: Icons.edit,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'View Tasks',
                    onPressed: () => context.push('/tasks'),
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

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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

  Map<String, dynamic> _getMockEmployee(String id) {
    final employees = {
      '1': {
        'name': 'John Doe',
        'email': 'john.doe@workbuddy.com',
        'phone': '+1 (555) 123-4567',
        'address': '123 Main St, City, State 12345',
        'position': 'Senior Developer',
        'department': 'Engineering',
        'status': 'Active',
        'employeeId': 'WB001',
        'joinDate': 'January 15, 2022',
        'manager': 'Sarah Wilson',
        'location': 'New York Office',
      },
    };

    return employees[id] ?? {
      'name': 'Unknown Employee',
      'email': 'unknown@workbuddy.com',
      'phone': 'N/A',
      'address': 'N/A',
      'position': 'N/A',
      'department': 'N/A',
      'status': 'Unknown',
      'employeeId': 'N/A',
      'joinDate': 'N/A',
      'manager': 'N/A',
      'location': 'N/A',
    };
  }
}
