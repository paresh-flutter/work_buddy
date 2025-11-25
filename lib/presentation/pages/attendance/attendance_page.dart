import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../domain/entities/attendance.dart';
import '../../../core/utils/role_manager.dart';
import '../../../core/theme/app_theme.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  bool _isLoading = false;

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
                title: const Text('Attendance', style: TextStyle(color: Colors.white)),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                actionsIconTheme: IconThemeData(color: Colors.white),
                iconTheme: IconThemeData(color: Colors.white),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getRoleColor(currentUser.role),
                        AppTheme.getRoleColor(currentUser.role).withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.history),
                    onPressed: () => context.push('/attendance/history'),
                  ),
                  // if (RoleManager.hasPermission(currentUser, Permission.viewAllAttendance))
                  //   IconButton(
                  //     icon: const Icon(Icons.analytics),
                  //     onPressed: () => context.push('/attendance/reports'),
                  //   ),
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

    // Get today's attendance
    final today = DateTime.now();
    final todayAttendance = appDataState.filteredAttendance.where((attendance) =>
      attendance.employeeId == currentUser.id &&
      attendance.date.year == today.year &&
      attendance.date.month == today.month &&
      attendance.date.day == today.day
    ).firstOrNull;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AppDataBloc>().add(AppDataRefresh());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Status Card
            _buildStatusCard(todayAttendance, currentUser),
            const SizedBox(height: 24),

            // Check In/Out Button
            _buildCheckInOutButton(todayAttendance, currentUser),
            const SizedBox(height: 24),

            // Today's Summary
            _buildTodaySummary(todayAttendance),
            const SizedBox(height: 24),

            // Weekly Summary
            _buildWeeklySummary(appDataState, currentUser),
            const SizedBox(height: 24),

            // Quick Actions
            _buildQuickActions(currentUser),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(Attendance? todayAttendance, currentUser) {
    final isCheckedIn = todayAttendance?.checkInTime != null && todayAttendance?.checkOutTime == null;
    final isCompleted = todayAttendance?.checkInTime != null && todayAttendance?.checkOutTime != null;

    IconData icon;
    Color color;
    String status;

    if (isCompleted) {
      icon = Icons.check_circle;
      color = Colors.green;
      status = 'Day Completed';
    } else if (isCheckedIn) {
      icon = Icons.work;
      color = Colors.blue;
      status = 'Checked In';
    } else {
      icon = Icons.work_off;
      color = Colors.grey;
      status = 'Not Checked In';
    }

    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(icon, size: 64, color: color),
              const SizedBox(height: 16),
              Text(
                status,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (todayAttendance?.checkInTime != null) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'In: ${_formatTime(todayAttendance!.checkInTime!)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                    if (todayAttendance.checkOutTime != null) ...[
                      const SizedBox(width: 16),
                      Icon(Icons.logout, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Out: ${_formatTime(todayAttendance.checkOutTime!)}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (isCheckedIn) ...[
                const SizedBox(height: 8),
                Text(
                  'Working for ${_getWorkingDuration(todayAttendance!)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckInOutButton(Attendance? todayAttendance, currentUser) {
    final isCheckedIn = todayAttendance?.checkInTime != null && todayAttendance?.checkOutTime == null;
    final isCompleted = todayAttendance?.checkInTime != null && todayAttendance?.checkOutTime != null;

    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              'Work day completed!',
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      onPressed: _isLoading ? null : () => _toggleCheckInOut(todayAttendance, currentUser),
      style: ElevatedButton.styleFrom(
        backgroundColor: isCheckedIn ? Colors.red : AppTheme.getRoleColor(currentUser.role),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(isCheckedIn ? Icons.logout : Icons.login),
                const SizedBox(width: 8),
                Text(
                  isCheckedIn ? 'Check Out' : 'Check In',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
    );
  }

  Widget _buildTodaySummary(Attendance? todayAttendance) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Today\'s Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              'Status',
              _getStatusText(todayAttendance),
              _getStatusColor(todayAttendance),
            ),
            _buildSummaryRow(
              'Working Hours',
              _getWorkingHours(todayAttendance),
              Colors.blue,
            ),
            _buildSummaryRow(
              'Break Time',
              '1h 30m', // This could be calculated from break records
              Colors.orange,
            ),
            _buildSummaryRow(
              'Overtime',
              _getOvertime(todayAttendance),
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklySummary(AppDataLoaded appDataState, currentUser) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    final weekAttendance = appDataState.filteredAttendance.where((attendance) =>
      attendance.employeeId == currentUser.id &&
      attendance.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
      attendance.date.isBefore(now.add(const Duration(days: 1)))
    ).toList();

    final totalDays = weekAttendance.length;
    final presentDays = weekAttendance.where((a) => a.status == 'present').length;
    final totalHours = weekAttendance.fold(0.0, (sum, a) => sum + a.workingHours);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This Week\'s Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildWeeklyStatCard(
                    'Days Present',
                    '$presentDays/$totalDays',
                    Icons.calendar_today,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildWeeklyStatCard(
                    'Total Hours',
                    '${totalHours.toStringAsFixed(1)}h',
                    Icons.access_time,
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(currentUser) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/attendance/history'),
                icon: const Icon(Icons.history),
                label: const Text('History'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/leaves/apply'),
                icon: const Icon(Icons.beach_access),
                label: const Text('Apply Leave'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        if (RoleManager.hasPermission(currentUser, Permission.viewAllAttendance)) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/attendance/reports'),
              icon: const Icon(Icons.analytics),
              label: const Text('View Team Reports'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _toggleCheckInOut(Attendance? todayAttendance, currentUser) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now();
      
      if (todayAttendance?.checkInTime != null && todayAttendance?.checkOutTime == null) {
        // Check out
        final workingHours = now.difference(todayAttendance!.checkInTime!).inMinutes / 60.0;
        final updatedAttendance = todayAttendance.copyWith(
          checkOutTime: now,
          workingHours: workingHours,
          overtime: workingHours > 8 ? workingHours - 8 : 0.0,
          updatedAt: now,
        );

        context.read<AppDataBloc>().add(UpdateAttendanceEvent(updatedAttendance));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Checked out successfully! Worked ${workingHours.toStringAsFixed(1)} hours'),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'View',
                textColor: Colors.white,
                onPressed: () => context.push('/attendance/history'),
              ),
            ),
          );
        }
      } else {
        // Check in
        final attendance = Attendance(
          id: '${currentUser.id}_${now.year}_${now.month}_${now.day}',
          employeeId: currentUser.id,
          date: DateTime(now.year, now.month, now.day),
          checkInTime: now,
          status: 'present',
          workingHours: 0.0,
          overtime: 0.0,
          createdAt: now,
          updatedAt: now,
        );

        context.read<AppDataBloc>().add(MarkAttendanceEvent(attendance));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Checked in successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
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

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _getStatusText(Attendance? attendance) {
    if (attendance?.checkInTime != null && attendance?.checkOutTime != null) {
      return 'Completed';
    }
    if (attendance?.checkInTime != null) {
      return 'Working';
    }
    return 'Not Started';
  }

  Color _getStatusColor(Attendance? attendance) {
    if (attendance?.checkInTime != null && attendance?.checkOutTime != null) {
      return Colors.green;
    }
    if (attendance?.checkInTime != null) {
      return Colors.blue;
    }
    return Colors.grey;
  }

  String _getWorkingHours(Attendance? attendance) {
    if (attendance?.checkInTime == null) return '0h 0m';
    
    final endTime = attendance?.checkOutTime ?? DateTime.now();
    final duration = endTime.difference(attendance!.checkInTime!);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    return '${hours}h ${minutes}m';
  }

  String _getWorkingDuration(Attendance attendance) {
    final now = DateTime.now();
    final duration = now.difference(attendance.checkInTime!);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    return '${hours}h ${minutes}m';
  }

  String _getOvertime(Attendance? attendance) {
    if (attendance?.checkInTime == null) return '0h 0m';
    
    final endTime = attendance?.checkOutTime ?? DateTime.now();
    final duration = endTime.difference(attendance!.checkInTime!);
    final totalHours = duration.inHours;
    
    if (totalHours > 8) {
      final overtimeHours = totalHours - 8;
      final overtimeMinutes = (duration.inMinutes % 60);
      return '${overtimeHours}h ${overtimeMinutes}m';
    }
    
    return '0h 0m';
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
