import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../domain/entities/leave_request.dart';
import '../../../core/theme/app_theme.dart';

class LeaveApplyPage extends StatefulWidget {
  const LeaveApplyPage({super.key});

  @override
  State<LeaveApplyPage> createState() => _LeaveApplyPageState();
}

class _LeaveApplyPageState extends State<LeaveApplyPage> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  
  String _selectedLeaveType = 'Annual Leave';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isHalfDay = false;
  String _halfDayPeriod = 'Morning';
  bool _isLoading = false;

  final List<String> _leaveTypes = [
    'Annual Leave',
    'Sick Leave',
    'Personal Leave',
    'Emergency Leave',
    'Maternity Leave',
    'Paternity Leave',
    'Bereavement Leave',
    'Study Leave',
  ];

  final List<String> _halfDayPeriods = ['Morning', 'Afternoon'];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final currentUser = authState.user;

        return BlocBuilder<AppDataBloc, AppDataState>(
          builder: (context, appDataState) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Apply for Leave'),
                backgroundColor: AppTheme.getRoleColor(currentUser.role),
                foregroundColor: Colors.white,
                actions: [
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
              body: _buildBody(appDataState, currentUser),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(AppDataState appDataState, currentUser) {
    if (appDataState is AppDataLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (appDataState is AppDataError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${appDataState.message}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<AppDataBloc>().add(AppDataRefresh()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (appDataState is! AppDataLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    // Calculate leave balance
    final myLeaves = appDataState.filteredLeaves
        .where((leave) => leave.employeeId == currentUser.id)
        .toList();

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Leave Balance Card
          _buildLeaveBalanceCard(myLeaves),
          const SizedBox(height: 24),

          // Leave Type Selection
          DropdownButtonFormField<String>(
            value: _selectedLeaveType,
            decoration: const InputDecoration(
              labelText: 'Leave Type *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
            items: _leaveTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Row(
                  children: [
                    Icon(
                      _getLeaveTypeIcon(type),
                      size: 20,
                      color: _getLeaveTypeColor(type),
                    ),
                    const SizedBox(width: 8),
                    Text(type),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedLeaveType = value!;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a leave type';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Half Day Toggle
          SwitchListTile(
            title: const Text('Half Day Leave'),
            subtitle: const Text('Apply for half day instead of full day'),
            value: _isHalfDay,
            onChanged: (value) {
              setState(() {
                _isHalfDay = value;
                if (value) {
                  _endDate = _startDate; // Set end date same as start date for half day
                }
              });
            },
            activeColor: AppTheme.getRoleColor(currentUser.role),
          ),

          // Half Day Period (if half day is selected)
          if (_isHalfDay) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _halfDayPeriod,
              decoration: const InputDecoration(
                labelText: 'Half Day Period',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.schedule),
              ),
              items: _halfDayPeriods.map((period) {
                return DropdownMenuItem(
                  value: period,
                  child: Text(period),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _halfDayPeriod = value!;
                });
              },
            ),
          ],
          const SizedBox(height: 16),

          // Start Date Selection
          InkWell(
            onTap: _selectStartDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: _isHalfDay ? 'Date *' : 'Start Date *',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.calendar_today),
                errorText: _startDate == null ? null : _validateDates(),
              ),
              child: Text(
                _startDate != null
                    ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                    : _isHalfDay ? 'Select date' : 'Select start date',
                style: TextStyle(
                  color: _startDate != null ? null : Colors.grey[600],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // End Date Selection (only for full day leaves)
          if (!_isHalfDay) ...[
            InkWell(
              onTap: _selectEndDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'End Date *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.event),
                  errorText: _endDate == null ? null : _validateDates(),
                ),
                child: Text(
                  _endDate != null
                      ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                      : 'Select end date',
                  style: TextStyle(
                    color: _endDate != null ? null : Colors.grey[600],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Duration Display
          if (_startDate != null && (_endDate != null || _isHalfDay)) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getRoleColor(currentUser.role).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.getRoleColor(currentUser.role).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppTheme.getRoleColor(currentUser.role),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Leave Duration',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.getRoleColor(currentUser.role),
                          ),
                        ),
                        Text(
                          _isHalfDay
                              ? '0.5 day ($_halfDayPeriod)'
                              : '${_calculateLeaveDays()} day${_calculateLeaveDays() > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Reason for Leave
          TextFormField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Reason for Leave *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description),
              alignLabelWithHint: true,
            ),
            maxLines: 4,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please provide a reason for leave';
              }
              if (value.trim().length < 10) {
                return 'Please provide a more detailed reason (at least 10 characters)';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),

          // Submit Button
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => context.pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitLeaveRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getRoleColor(currentUser.role),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Request'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveBalanceCard(List<LeaveRequest> myLeaves) {
    // Calculate leave statistics
    final currentYear = DateTime.now().year;
    final thisYearLeaves = myLeaves.where((leave) =>
      leave.startDate.year == currentYear && leave.status == 'approved'
    ).toList();

    double totalLeaveTaken = 0;
    for (final leave in thisYearLeaves) {
      if (leave.isHalfDay) {
        totalLeaveTaken += 0.5;
      } else {
        final days = leave.endDate.difference(leave.startDate).inDays + 1;
        totalLeaveTaken += days;
      }
    }

    const double totalLeaveEntitlement = 25.0; // Annual leave entitlement
    final double remainingLeave = totalLeaveEntitlement - totalLeaveTaken;

    final pendingLeaves = myLeaves.where((leave) => leave.status == 'pending').length;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.beach_access, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Leave Balance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$currentYear',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildBalanceItem(
                    'Remaining',
                    '${remainingLeave.toStringAsFixed(1)} days',
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildBalanceItem(
                    'Used',
                    '${totalLeaveTaken.toStringAsFixed(1)} days',
                    Colors.orange,
                    Icons.schedule,
                  ),
                ),
                Expanded(
                  child: _buildBalanceItem(
                    'Pending',
                    '$pendingLeaves requests',
                    Colors.blue,
                    Icons.pending,
                  ),
                ),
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
                    Text(
                      'Annual Leave Usage',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${(totalLeaveTaken / totalLeaveEntitlement * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: totalLeaveTaken / totalLeaveEntitlement,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    totalLeaveTaken / totalLeaveEntitlement > 0.8
                        ? Colors.red
                        : totalLeaveTaken / totalLeaveEntitlement > 0.6
                            ? Colors.orange
                            : Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
        if (_isHalfDay) {
          _endDate = date;
        } else if (_endDate != null && date.isAfter(_endDate!)) {
          _endDate = null; // Reset end date if start date is after end date
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start date first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate!.add(const Duration(days: 1)),
      firstDate: _startDate!,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _endDate = date;
      });
    }
  }

  String? _validateDates() {
    if (_startDate == null) return 'Please select start date';
    if (!_isHalfDay && _endDate == null) return 'Please select end date';
    if (!_isHalfDay && _endDate != null && _startDate!.isAfter(_endDate!)) {
      return 'Start date cannot be after end date';
    }
    return null;
  }

  int _calculateLeaveDays() {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  Future<void> _submitLeaveRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (!_isHalfDay && _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select end date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    final currentUser = authState.user;

    setState(() {
      _isLoading = true;
    });

    try {
      final leaveRequest = LeaveRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        employeeId: currentUser.id,
        type: _selectedLeaveType,
        startDate: _startDate!,
        endDate: _isHalfDay ? _startDate! : _endDate!,
        reason: _reasonController.text.trim(),
        status: 'pending',
        isHalfDay: _isHalfDay,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<AppDataBloc>().add(CreateLeaveRequestEvent(leaveRequest));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Leave request submitted successfully!'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () => context.push('/leaves'),
            ),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting leave request: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  IconData _getLeaveTypeIcon(String leaveType) {
    switch (leaveType) {
      case 'Annual Leave':
        return Icons.beach_access;
      case 'Sick Leave':
        return Icons.local_hospital;
      case 'Personal Leave':
        return Icons.person;
      case 'Emergency Leave':
        return Icons.emergency;
      case 'Maternity Leave':
        return Icons.child_care;
      case 'Paternity Leave':
        return Icons.family_restroom;
      case 'Bereavement Leave':
        return Icons.sentiment_very_dissatisfied;
      case 'Study Leave':
        return Icons.school;
      default:
        return Icons.event_available;
    }
  }

  Color _getLeaveTypeColor(String leaveType) {
    switch (leaveType) {
      case 'Annual Leave':
        return Colors.blue;
      case 'Sick Leave':
        return Colors.red;
      case 'Personal Leave':
        return Colors.purple;
      case 'Emergency Leave':
        return Colors.orange;
      case 'Maternity Leave':
        return Colors.pink;
      case 'Paternity Leave':
        return Colors.indigo;
      case 'Bereavement Leave':
        return Colors.grey;
      case 'Study Leave':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }
}
