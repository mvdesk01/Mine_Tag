import 'package:mine_tags/databse/databasehelper.dart';
import 'package:mine_tags/model/login_model.dart';
import 'package:sqflite/sqflite.dart';



class AuthLocalService {

  Future<void> saveUser(UserModel user) async {

    final db = await DBHelper.database;

    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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

    return null;
  }
}