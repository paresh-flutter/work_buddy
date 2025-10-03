import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../../core/utils/role_manager.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'This Month';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppDataBloc, AppDataState>(
      builder: (context, state) {
        if (state is AppDataLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is AppDataError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Analytics')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<AppDataBloc>().add(AppDataRefresh()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = state is AppDataLoaded ? state : null;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Analytics'),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Tasks'),
                Tab(text: 'Attendance'),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                initialValue: _selectedPeriod,
                onSelected: (value) {
                  setState(() {
                    _selectedPeriod = value;
                  });
                },
                itemBuilder: (context) => [
                  'This Week',
                  'This Month',
                  'This Quarter',
                  'This Year',
                ].map((period) => PopupMenuItem(
                  value: period,
                  child: Text(period),
                )).toList(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_selectedPeriod),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(data),
              _buildTasksTab(data),
              _buildAttendanceTab(data),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewTab(AppDataLoaded? data) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final tasks = data.filteredTasks;
    final employees = data.filteredEmployees;
    
    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.status == 'completed').length;
    final inProgressTasks = tasks.where((t) => t.status == 'in_progress').length;
    final overdueTasks = tasks.where((t) => 
      t.dueDate != null && t.dueDate!.isBefore(DateTime.now()) && t.status != 'completed'
    ).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Key Metrics with real data
          Row(
            children: [
              Expanded(child: _buildMetricCard('Total Tasks', '$totalTasks', Icons.task_alt, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _buildMetricCard('Completed', '$completedTasks', Icons.check_circle, Colors.green)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMetricCard('In Progress', '$inProgressTasks', Icons.schedule, Colors.orange)),
              const SizedBox(width: 12),
              Expanded(child: _buildMetricCard('Overdue', '$overdueTasks', Icons.warning, Colors.red)),
            ],
          ),
          const SizedBox(height: 24),

          // Productivity Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Productivity Trend',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                if (value.toInt() >= 0 && value.toInt() < days.length) {
                                  return Text(days[value.toInt()]);
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 3),
                              FlSpot(1, 4),
                              FlSpot(2, 2),
                              FlSpot(3, 5),
                              FlSpot(4, 4),
                              FlSpot(5, 3),
                              FlSpot(6, 4),
                            ],
                            isCurved: true,
                            color: Theme.of(context).primaryColor,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Team Performance
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Team Performance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (RoleManager.hasPermission(data.currentUser, Permission.viewEmployees))
                    ...employees.take(5).map((employee) {
                      final employeeTasks = tasks.where((t) => t.assigneeId == employee.id).length;
                      final employeeCompleted = tasks.where((t) => 
                        t.assigneeId == employee.id && t.status == 'completed'
                      ).length;
                      final performance = employeeTasks > 0 ? (employeeCompleted / employeeTasks * 100) : 0.0;
                      return _buildTeamMemberRow(employee.name, performance);
                    })
                  else
                    const Text('Team performance data not available for your role'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksTab(AppDataLoaded? data) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final tasks = data.filteredTasks;
    final totalTasks = tasks.length;
    
    if (totalTasks == 0) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No tasks data available'),
          ],
        ),
      );
    }

    final completedTasks = tasks.where((t) => t.status == 'completed').length;
    final inProgressTasks = tasks.where((t) => t.status == 'in_progress').length;
    final todoTasks = tasks.where((t) => t.status == 'todo').length;
    final overdueTasks = tasks.where((t) => 
      t.dueDate != null && t.dueDate!.isBefore(DateTime.now()) && t.status != 'completed'
    ).length;

    final highPriorityTasks = tasks.where((t) => t.priority == 'high').length;
    final mediumPriorityTasks = tasks.where((t) => t.priority == 'medium').length;
    final lowPriorityTasks = tasks.where((t) => t.priority == 'low').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Task Status Distribution
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Task Status Distribution',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          if (completedTasks > 0)
                            PieChartSectionData(
                              value: completedTasks.toDouble(),
                              title: 'Completed\n${((completedTasks / totalTasks) * 100).round()}%',
                              color: Colors.green,
                              radius: 60,
                            ),
                          if (inProgressTasks > 0)
                            PieChartSectionData(
                              value: inProgressTasks.toDouble(),
                              title: 'In Progress\n${((inProgressTasks / totalTasks) * 100).round()}%',
                              color: Colors.blue,
                              radius: 60,
                            ),
                          if (todoTasks > 0)
                            PieChartSectionData(
                              value: todoTasks.toDouble(),
                              title: 'To Do\n${((todoTasks / totalTasks) * 100).round()}%',
                              color: Colors.orange,
                              radius: 60,
                            ),
                          if (overdueTasks > 0)
                            PieChartSectionData(
                              value: overdueTasks.toDouble(),
                              title: 'Overdue\n${((overdueTasks / totalTasks) * 100).round()}%',
                              color: Colors.red,
                              radius: 60,
                            ),
                        ],
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Task Priority Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Task Priority Breakdown',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPriorityRow('High Priority', highPriorityTasks, Colors.red),
                  _buildPriorityRow('Medium Priority', mediumPriorityTasks, Colors.orange),
                  _buildPriorityRow('Low Priority', lowPriorityTasks, Colors.green),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTab(AppDataLoaded? data) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final attendance = data.filteredAttendance;
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    
    final monthlyAttendance = attendance.where((a) => 
      a.date.isAfter(currentMonth.subtract(const Duration(days: 1)))
    ).toList();

    final presentDays = monthlyAttendance.where((a) => a.status == 'present').length;
    final absentDays = monthlyAttendance.where((a) => a.status == 'absent').length;
    final lateDays = monthlyAttendance.where((a) => a.status == 'late').length;
    
    final totalHours = monthlyAttendance.fold<double>(0, (sum, a) => sum + a.workingHours);
    final avgHours = monthlyAttendance.isNotEmpty ? totalHours / monthlyAttendance.length : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Attendance Overview with real data
          Row(
            children: [
              Expanded(child: _buildMetricCard('Present Days', '$presentDays', Icons.check, Colors.green)),
              const SizedBox(width: 12),
              Expanded(child: _buildMetricCard('Absent Days', '$absentDays', Icons.close, Colors.red)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMetricCard('Late Arrivals', '$lateDays', Icons.schedule, Colors.orange)),
              const SizedBox(width: 12),
              Expanded(child: _buildMetricCard('Avg Hours', avgHours.toStringAsFixed(1), Icons.access_time, Colors.blue)),
            ],
          ),
          const SizedBox(height: 24),

          // Weekly Attendance Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Attendance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 10,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
                                if (value.toInt() >= 0 && value.toInt() < days.length) {
                                  return Text(days[value.toInt()]);
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _generateWeeklyAttendanceData(monthlyAttendance),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamMemberRow(String name, double performance) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            child: Text(name[0]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: performance / 100,
                  backgroundColor: Colors.grey[300],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('${performance.toInt()}%'),
        ],
      ),
    );
  }

  Widget _buildPriorityRow(String priority, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(priority)),
          Text(
            count.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _generateWeeklyAttendanceData(List attendance) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    return List.generate(5, (index) {
      final day = weekStart.add(Duration(days: index));
      final dayAttendance = attendance.where((a) => 
        a.date.year == day.year &&
        a.date.month == day.month &&
        a.date.day == day.day
      ).firstOrNull;
      
      final hours = dayAttendance?.workingHours ?? 0.0;
      return BarChartGroupData(
        x: index, 
        barRods: [BarChartRodData(toY: hours, color: Colors.blue)]
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
