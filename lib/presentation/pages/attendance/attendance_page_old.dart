import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/custom_button.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  bool _isCheckedIn = false;
  DateTime? _checkInTime;
  DateTime? _checkOutTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/attendance/history'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _isCheckedIn ? Icons.work : Icons.work_off,
                      size: 64,
                      color: _isCheckedIn ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isCheckedIn ? 'Checked In' : 'Not Checked In',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isCheckedIn ? Colors.green : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_checkInTime != null)
                      Text(
                        'Check-in: ${_formatTime(_checkInTime!)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    if (_checkOutTime != null)
                      Text(
                        'Check-out: ${_formatTime(_checkOutTime!)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Check In/Out Button
            CustomButton(
              text: _isCheckedIn ? 'Check Out' : 'Check In',
              onPressed: _toggleCheckInOut,
              backgroundColor: _isCheckedIn ? Colors.red : Colors.green,
              icon: _isCheckedIn ? Icons.logout : Icons.login,
            ),
            
            const SizedBox(height: 24),
            
            // Today's Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Date', _formatDate(DateTime.now())),
                    _buildSummaryRow('Status', _isCheckedIn ? 'Present' : 'Not Started'),
                    _buildSummaryRow('Working Hours', _calculateWorkingHours()),
                    _buildSummaryRow('Break Time', '1h 30m'),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'History',
                    onPressed: () => context.push('/attendance/history'),
                    outlined: true,
                    icon: Icons.history,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Reports',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reports feature coming soon!')),
                      );
                    },
                    outlined: true,
                    icon: Icons.analytics,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _toggleCheckInOut() {
    setState(() {
      if (_isCheckedIn) {
        // Check out
        _checkOutTime = DateTime.now();
        _isCheckedIn = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully checked out!'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        // Check in
        _checkInTime = DateTime.now();
        _checkOutTime = null;
        _isCheckedIn = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully checked in!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _calculateWorkingHours() {
    if (_checkInTime == null) return '0h 0m';
    
    final endTime = _checkOutTime ?? DateTime.now();
    final duration = endTime.difference(_checkInTime!);
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    return '${hours}h ${minutes}m';
  }
}
