import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedDepartment = 'All';
  
  final List<String> _departments = ['All', 'Engineering', 'HR', 'Marketing', 'Sales', 'Finance'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/employees/create'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search employees...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    // TODO: Implement search
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Department: '),
                    Expanded(
                      child: DropdownButton<String>(
                        value: _selectedDepartment,
                        isExpanded: true,
                        items: _departments.map((dept) {
                          return DropdownMenuItem(
                            value: dept,
                            child: Text(dept),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDepartment = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Employee List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _getMockEmployees().length,
              itemBuilder: (context, index) {
                final employee = _getMockEmployees()[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        employee['name'].split(' ').map((n) => n[0]).join(''),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      employee['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${employee['position']} • ${employee['department']}'),
                        Text(
                          employee['email'],
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'view':
                            context.push('/employees/${employee['id']}');
                            break;
                          case 'edit':
                            context.push('/employees/${employee['id']}/edit');
                            break;
                          case 'delete':
                            _showDeleteDialog(employee['name']);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: ListTile(
                            leading: Icon(Icons.visibility),
                            title: Text('View'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: ListTile(
                            leading: Icon(Icons.edit),
                            title: Text('Edit'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text('Delete', style: TextStyle(color: Colors.red)),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => context.push('/employees/${employee['id']}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/employees/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Map<String, dynamic>> _getMockEmployees() {
    return [
      {
        'id': '1',
        'name': 'John Doe',
        'email': 'john.doe@workbuddy.com',
        'position': 'Senior Developer',
        'department': 'Engineering',
        'status': 'Active',
      },
      {
        'id': '2',
        'name': 'Jane Smith',
        'email': 'jane.smith@workbuddy.com',
        'position': 'HR Manager',
        'department': 'HR',
        'status': 'Active',
      },
      {
        'id': '3',
        'name': 'Mike Johnson',
        'email': 'mike.johnson@workbuddy.com',
        'position': 'Marketing Specialist',
        'department': 'Marketing',
        'status': 'Active',
      },
      {
        'id': '4',
        'name': 'Sarah Wilson',
        'email': 'sarah.wilson@workbuddy.com',
        'position': 'Sales Representative',
        'department': 'Sales',
        'status': 'Active',
      },
      {
        'id': '5',
        'name': 'David Brown',
        'email': 'david.brown@workbuddy.com',
        'position': 'Financial Analyst',
        'department': 'Finance',
        'status': 'Active',
      },
    ];
  }

  void _showDeleteDialog(String employeeName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete $employeeName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$employeeName deleted successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
