import 'package:flutter_essentials/core/result.dart';
import 'package:flutter_essentials/features/auth/domain/entity/user.dart';
import 'package:flutter_essentials/features/auth/domain/repository/auth_repository.dart';

class AuthCase {
  final AuthRepository repository;
  AuthCase(this.repository);

  Future<Result<User>> call({required String email, required String password}) {
    return repository.login(email, password);
  }
}
