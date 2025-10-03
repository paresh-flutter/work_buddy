import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class ProjectFormPage extends StatefulWidget {
  final String? projectId;

  const ProjectFormPage({super.key, this.projectId});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  final _clientController = TextEditingController();
  
  String _selectedStatus = 'active';
  String _selectedPriority = 'medium';
  String? _selectedManager;
  DateTime? _startDate;
  DateTime? _dueDate;
  List<String> _selectedTeamMembers = [];

  final List<String> _statuses = ['active', 'on_hold', 'completed', 'cancelled'];
  final List<String> _priorities = ['low', 'medium', 'high'];
  final List<Map<String, String>> _managers = [
    {'id': '1', 'name': 'John Doe'},
    {'id': '2', 'name': 'Jane Smith'},
    {'id': '3', 'name': 'Mike Johnson'},
  ];
  final List<Map<String, String>> _teamMembers = [
    {'id': '1', 'name': 'Alice Brown'},
    {'id': '2', 'name': 'Bob Wilson'},
    {'id': '3', 'name': 'Carol Davis'},
    {'id': '4', 'name': 'David Miller'},
    {'id': '5', 'name': 'Eva Garcia'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _loadProject();
    }
  }

  void _loadProject() {
    // Mock loading project data
    _nameController.text = 'Mobile App Redesign';
    _descriptionController.text = 'Complete redesign of the mobile application with new UI/UX patterns';
    _budgetController.text = '50000';
    _clientController.text = 'Internal';
    _selectedStatus = 'active';
    _selectedPriority = 'high';
    _selectedManager = '1';
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _dueDate = DateTime.now().add(const Duration(days: 60));
    _selectedTeamMembers = ['1', '2', '3'];
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.projectId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Project' : 'Create Project'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteConfirmation,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project Name
              CustomTextField(
                controller: _nameController,
                label: 'Project Name',
                hintText: 'Enter project name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a project name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                hintText: 'Enter project description',
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a project description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Manager Selection
              DropdownButtonFormField<String>(
                initialValue: _selectedManager,
                decoration: const InputDecoration(
                  labelText: 'Project Manager',
                  border: OutlineInputBorder(),
                ),
                items: _managers.map((manager) {
                  return DropdownMenuItem<String>(
                    value: manager['id'],
                    child: Text(manager['name']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedManager = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a project manager';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Client
              CustomTextField(
                controller: _clientController,
                label: 'Client',
                hintText: 'Enter client name (optional)',
              ),
              const SizedBox(height: 16),

              // Budget
              CustomTextField(
                controller: _budgetController,
                label: 'Budget',
                hintText: 'Enter budget amount (optional)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Status Selection
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _statuses.map((status) {
                  return _buildStatusChip(status);
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Priority Selection
              Text(
                'Priority',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: _priorities.map((priority) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildPriorityChip(priority),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Date Selection
              Row(
                children: [
                  Expanded(
                    child: _buildDateSelector(
                      'Start Date',
                      _startDate,
                      (date) => setState(() => _startDate = date),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDateSelector(
                      'Due Date',
                      _dueDate,
                      (date) => setState(() => _dueDate = date),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Team Members Selection
              Text(
                'Team Members',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: _teamMembers.map((member) {
                    final isSelected = _selectedTeamMembers.contains(member['id']);
                    return CheckboxListTile(
                      title: Text(member['name']!),
                      value: isSelected,
                      onChanged: (selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedTeamMembers.add(member['id']!);
                          } else {
                            _selectedTeamMembers.remove(member['id']);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel',
                      onPressed: () => context.pop(),
                      outlined: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      text: isEditing ? 'Update Project' : 'Create Project',
                      onPressed: _saveProject,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final isSelected = _selectedStatus == status;
    
    return FilterChip(
      label: Text(status.replaceAll('_', ' ').toUpperCase()),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedStatus = status;
          });
        }
      },
      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildPriorityChip(String priority) {
    final isSelected = _selectedPriority == priority;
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

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPriority = priority;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          priority.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(String label, DateTime? date, Function(DateTime) onDateSelected) {
    return GestureDetector(
      onTap: () async {
        final selectedDate = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime.now().subtract(const Duration(days: 365)),
          lastDate: DateTime.now().add(const Duration(days: 1095)),
        );
        if (selectedDate != null) {
          onDateSelected(selectedDate);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date == null ? 'Select Date' : _formatDate(date),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProject() {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a start date'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      if (_dueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a due date'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_dueDate!.isBefore(_startDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Due date cannot be before start date'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Mock save operation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.projectId != null 
            ? 'Project updated successfully' 
            : 'Project created successfully'
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project'),
        content: const Text('Are you sure you want to delete this project? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteProject();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteProject() {
    // Mock delete operation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Project deleted successfully'),
        backgroundColor: Colors.red,
      ),
    );
    context.pop();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _clientController.dispose();
    super.dispose();
  }
}
