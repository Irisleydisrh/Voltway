import 'package:voltway/domain/entities/user.dart';

class UserFactory {

  static User createFromJson(Map<String, dynamic> json) {
    return User.fromJson(json);
  }

  static User createEmpty() {
    return User(
      id: '',
      email: '',
      emailVerified: false,
      phoneVerified: false,
      createdAt: DateTime.now(),
      lastSignInTime: DateTime.now(),
      preferences: const {},
    );
  }
}
