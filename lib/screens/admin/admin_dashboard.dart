import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../config/theme.dart';
import 'admin_requirements_screen.dart';
import 'admin_semesters_screen.dart';
import 'admin_user_submissions_screen.dart';
import '../profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      provider.fetchUsers();
      provider.fetchDepartments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _UserManagementTab(),
      const AdminRequirementsScreen(),
      const AdminSemestersScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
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
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textMuted,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Requirements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Semesters',
          ),
        ],
      ),
    );
  }
}

// ─── User Management Tab ────────────────────────────────────

class _UserManagementTab extends StatelessWidget {
  const _UserManagementTab();

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return RefreshIndicator(
      onRefresh: adminProvider.fetchUsers,
      child: adminProvider.isLoading && adminProvider.users.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Stats Row
                Row(
                  children: [
                    _StatCard(
                      title: 'PENDING',
                      value: adminProvider.pendingCount.toString(),
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      title: 'ACTIVE',
                      value: adminProvider.activeUsersCount.toString(),
                      color: AppTheme.success,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      title: 'TOTAL',
                      value: adminProvider.users.length.toString(),
                      color: AppTheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'System Users',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showUserModal(context),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: const Text('Add User'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // User List
                ...adminProvider.users.map(
                  (user) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppTheme.primary.withOpacity(
                                  0.1,
                                ),
                                child: Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      user.email,
                                      style: const TextStyle(
                                        color: AppTheme.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: user.status == 'pending'
                                      ? AppTheme.warning.withOpacity(0.1)
                                      : AppTheme.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  user.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: user.status == 'pending'
                                        ? AppTheme.warning
                                        : AppTheme.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.secondary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  user.role.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                user.department ??
                                    (user.role == 'admin'
                                        ? 'ALL (Admin)'
                                        : 'N/A'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              const Spacer(),
                              // Action buttons
                              if (user.status == 'pending')
                                IconButton(
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.success,
                                  ),
                                  iconSize: 22,
                                  onPressed: () async {
                                    final success =
                                        await Provider.of<AdminProvider>(
                                          context,
                                          listen: false,
                                        ).approveUser(user.id);
                                    if (success && context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('User approved!'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: AppTheme.textMuted,
                                ),
                                iconSize: 20,
                                onPressed: () =>
                                    _showUserModal(context, user: user),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppTheme.error,
                                ),
                                iconSize: 20,
                                onPressed: () =>
                                    _confirmDelete(context, user.id),
                              ),
                              if (user.roles.contains('faculty'))
                                IconButton(
                                  icon: const Icon(
                                    Icons.description,
                                    color: AppTheme.primary,
                                  ),
                                  iconSize: 20,
                                  tooltip: 'View Submissions',
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AdminUserSubmissionsScreen(
                                            userId: user.id,
                                            userName: user.name,
                                            department: user.department,
                                          ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _showUserModal(BuildContext context, {dynamic user}) {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final isEditing = user != null;

    String name = isEditing ? user.name : '';
    String email = isEditing ? user.email : '';
    String password = '';
    String role = isEditing ? user.role : 'faculty';
    String departmentId = '';

    if (isEditing && user.department != null) {
      // Try to find department ID
      final dept = adminProvider.departments.firstWhere(
        (d) => d['name'] == user.department,
        orElse: () => {},
      );
      if (dept.isNotEmpty) departmentId = dept['id'].toString();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Edit User' : 'Add New User',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    controller: TextEditingController(text: name),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                    ),
                    controller: TextEditingController(text: email),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (v) => email = v,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      labelText: isEditing
                          ? 'Password (leave blank to keep)'
                          : 'Password',
                    ),
                    obscureText: true,
                    onChanged: (v) => password = v,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [
                      DropdownMenuItem(
                        value: 'faculty',
                        child: Text('Faculty'),
                      ),
                      DropdownMenuItem(
                        value: 'program_chair',
                        child: Text('Program Chair'),
                      ),
                      DropdownMenuItem(value: 'dean', child: Text('Dean')),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    ],
                    onChanged: (v) => setModalState(() => role = v!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: departmentId.isNotEmpty ? departmentId : null,
                    decoration: InputDecoration(
                      labelText:
                          'Department ${role == 'admin' ? '(Optional)' : ''}',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Select Department'),
                      ),
                      ...adminProvider.departments.map(
                        (d) => DropdownMenuItem(
                          value: d['id'].toString(),
                          child: Text(d['name']),
                        ),
                      ),
                    ],
                    onChanged: (v) => departmentId = v ?? '',
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final payload = {
                          'name': name,
                          'email': email,
                          'role': role,
                          if (password.isNotEmpty) 'password': password,
                          if (departmentId.isNotEmpty)
                            'department_id': departmentId,
                        };

                        bool success;
                        if (isEditing) {
                          success = await adminProvider.updateUser(
                            user.id,
                            payload,
                          );
                        } else {
                          payload['password'] = password;
                          success = await adminProvider.createUser(payload);
                        }

                        if (success && ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEditing ? 'User updated!' : 'User created!',
                              ),
                            ),
                          );
                        } else if (ctx.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                adminProvider.errorMessage ??
                                    'Operation failed',
                              ),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(isEditing ? 'Update User' : 'Create User'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, int userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User?'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await Provider.of<AdminProvider>(
                context,
                listen: false,
              ).deleteUser(userId);
              if (success && context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('User deleted!')));
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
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
          border: Border(left: BorderSide(color: color, width: 4)),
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
