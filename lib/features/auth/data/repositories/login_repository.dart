

import 'package:mine_tags/features/auth/data/datasources/login_local_datasource.dart';
import 'package:mine_tags/features/auth/data/models/login_model.dart';
import 'package:mine_tags/features/auth/data/datasources/login_remote_datasource.dart';

import '../../../../core/network/network_helper.dart';

class AuthRepository {

  final AuthApiService apiService =
  AuthApiService();

  final AuthLocalService localService =
  AuthLocalService();

  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {

    bool hasInternet =
    await NetworkHelper.hasInternet();
    if (hasInternet) {
      try {

        final user = await apiService.login(
          username: username,
          password: password,
        );

        if (user != null) {

          // SAVE USER LOCALLY
          await localService.saveUser(user);

          print("USER SAVED OFFLINE");
        }

        return user;

      } catch (e) {

        print("API LOGIN FAILED : $e");

        return null;
      }
    }

    // =====================================
    // OFFLINE LOGIN
    // =====================================

    print("NO INTERNET -> OFFLINE LOGIN");

    return await localService.loginOffline(
      username: username,
      password: password,
    );
  }
}