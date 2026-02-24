import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dean_provider.dart';
import '../../config/theme.dart';
import '../profile_screen.dart';

class DeanDashboardScreen extends StatefulWidget {
  const DeanDashboardScreen({super.key});

  @override
  State<DeanDashboardScreen> createState() => _DeanDashboardScreenState();
}

class _DeanDashboardScreenState extends State<DeanDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DeanProvider>(context, listen: false).fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dean Dashboard'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Consumer<DeanProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.reports.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: provider.fetchAll,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Stats Cards
                Row(
                  children: [
                    _StatCard(
                      title: 'TOTAL',
                      value: provider.totalSubmissions.toString(),
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      title: 'COMPLIANCE',
                      value: '${provider.complianceRate}%',
                      color: AppTheme.success,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _StatCard(
                      title: 'PENDING',
                      value: provider.pendingSubmissions.toString(),
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      title: 'REJECTED',
                      value: provider.rejectedSubmissions.toString(),
                      color: AppTheme.error,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Department filter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Departmental Compliance',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.filter_list,
                        color: AppTheme.primary,
                      ),
                      onSelected: (value) {
                        provider.setSelectedDepartment(value);
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: '',
                          child: Text('All Departments'),
                        ),
                        ...provider.departments.map(
                          (d) => PopupMenuItem(
                            value: d['id'].toString(),
                            child: Text(d['name'] ?? ''),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Department reports
                if (provider.reports.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No reports available.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
                  )
                else
                  ...provider.reports.map((report) {
                    final total = (report['total'] ?? 0) as int;
                    final approved = (report['approved'] ?? 0) as int;
                    final pending = (report['pending'] ?? 0) as int;
                    final rejected = (report['rejected'] ?? 0) as int;
                    final compliancePercent = total > 0
                        ? (approved / total * 100).round()
                        : 0;

                    // Find department name
                    final deptName = provider.departments.firstWhere(
                      (d) => d['id'] == report['department_id'],
                      orElse: () => {
                        'name': 'Department #${report['department_id']}',
                      },
                    )['name'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              deptName ?? 'Unknown',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: total > 0 ? approved / total : 0,
                                backgroundColor: AppTheme.surface,
                                color: AppTheme.success,
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$compliancePercent% Compliance',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.success,
                                  ),
                                ),
                                Text(
                                  '$total total docs',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _MiniStat(
                                  label: 'Approved',
                                  value: approved.toString(),
                                  color: AppTheme.success,
                                ),
                                _MiniStat(
                                  label: 'Pending',
                                  value: pending.toString(),
                                  color: AppTheme.warning,
                                ),
                                _MiniStat(
                                  label: 'Rejected',
                                  value: rejected.toString(),
                                  color: AppTheme.error,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(bottom: BorderSide(color: color, width: 4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}
