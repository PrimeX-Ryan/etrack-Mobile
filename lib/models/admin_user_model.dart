class AdminUser {
  final int id;
  final String name;
  final String email;
  final List<String> roles;
  final String? department;
  final String status;
  final String createdAt;

  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    this.department,
    required this.status,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      roles: (json['roles'] as List)
          .map((role) => role['name'] as String)
          .toList(),
      department: json['department'] != null
          ? json['department']['name']
          : null,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'],
    );
  }

  String get role => roles.isNotEmpty ? roles.first : 'User';
}
