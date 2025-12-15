import '../../domain/entities/user.dart';

class UserMapper {
  static User jsonToEntity(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      fullName: map['fullName'],
      role: List<String>.from(map['roles'])
          .map((role) => role.toString())
          .toList(),
      token: map['token'] ?? '',
    );
  }
}
