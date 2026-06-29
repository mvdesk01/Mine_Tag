
 import 'package:mine_tags/features/auth/domain/entities/user_entity.dart';

import '../../../../core/network/network_helper.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/login_local_datasource.dart';
import '../datasources/login_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository{

  final AuthApiService authRemoteDataSource;

  final AuthLocalService authLocalDataSource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.authLocalDataSource,
  });

  @override
  void fetchLocation() {
    // TODO: implement fetchLocation
  }

  @override
  Future<UserEntity?> login({required String username, required String password}) async {

      bool hasInternet = await NetworkHelper.hasInternet();
      if (hasInternet) {
        try {

          final user = await authRemoteDataSource.login(
            username: username,
            password: password,
          );

          if (user != null) {
            // SAVE USER LOCALLY
            await authLocalDataSource.saveUser(user);
            print("USER SAVED OFFLINE");
          }
          return user?.toEntity();
        } catch (e) {
          print("API LOGIN FAILED : $e");
          return null;
        }
      }

      // =====================================
      // OFFLINE LOGIN
      // =====================================

      print("NO INTERNET -> OFFLINE LOGIN");

      final user = await authLocalDataSource.loginOffline(
        username: username,
        password: password,
      );

      return user?.toEntity();
  }

  
 }