import 'package:flutter_essentials/features/auth/domain/entity/user.dart';

class UserModel extends User {
  UserModel({
    required String id,
    required String name,
    required String email,
    required String token,
  }) : super(id: id, name: name, email: email, token: token);
}
