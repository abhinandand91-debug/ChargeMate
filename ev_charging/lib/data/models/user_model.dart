// lib/data/models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final bool isVerified;
  final double? totalEarnings; // for hosts

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.role = UserRole.user,
    this.isVerified = false,
    this.totalEarnings,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == (map['role'] ?? 'user'),
        orElse: () => UserRole.user,
      ),
      isVerified: map['isVerified'] ?? false,
      totalEarnings: (map['totalEarnings'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.name,
        'isVerified': isVerified,
        'totalEarnings': totalEarnings,
      };
}

enum UserRole { user, host }
