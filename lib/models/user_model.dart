class User {
  final int id;
  final String name;
  final String email;
  final List<String> roles;
  final String? department;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    this.department,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      roles: (json['roles'] as List)
          .map((role) => role['name'] as String)
          .toList(),
      department: json['department'] != null
          ? json['department']['name']
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'roles': roles.map((role) => {'name': role}).toList(),
      'department': department != null ? {'name': department} : null,
    };
  }

  String get role => roles.isNotEmpty ? roles.first : 'faculty';
}
