
import 'package:mine_tags/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {

  Future<UserEntity?> login({required String username, required String password});

  void fetchLocation();
}