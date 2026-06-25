import 'package:mine_tags/core/database/database_helper.dart';
import 'package:mine_tags/features/auth/data/models/login_model.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';
import 'package:sqflite/sqflite.dart';



class AuthLocalService {

  Future<void> saveUser(UserModel user) async {

    final db = await DBHelper.database;

    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace,);

    LogFileManager.writeLog("save user sqlite");
    LogFileManager1.writeLogg("save user sqlite");

  }

  Future<UserModel?> loginOffline({
    required String username,
    required String password,
  }) async {

    final db = await DBHelper.database;
    final result = await db.query(
      'users',

      where: 'userName = ? AND password = ?',

      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {

      return UserModel(
        userName: result.first['userName'].toString(),
        password: result.first['password'].toString(),
        outMsg: result.first['outMsg'].toString(),
      );
    }
    LogFileManager.writeLog("loginoffline");
    LogFileManager1.writeLogg("loginoffline");



    return null;
  }
}