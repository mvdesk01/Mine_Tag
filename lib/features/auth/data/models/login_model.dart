import '../../domain/entities/user_entity.dart';

class UserModel {

  final String userName;
  final String password;
  final String? outMsg;

  UserModel({
    required this.userName,
    required this.password,
    this.outMsg,
  });

  UserEntity toEntity() {
    return UserEntity(
      userName: userName,
      password: password,
      outMsg: outMsg,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      outMsg: json['OutMsg'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userName': userName,
      'password': password,
      'outMsg': outMsg,
    };
  }

}