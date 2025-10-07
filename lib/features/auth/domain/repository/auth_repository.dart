import 'package:flutter_essentials/core/result.dart';
import 'package:flutter_essentials/features/auth/domain/entity/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login(String email, String password);
}