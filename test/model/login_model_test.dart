

import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mine_tags/features/auth/data/models/login_model.dart';

import '../../lib/features/auth/data/models/location_model.dart';

void main(){
  test(
    'login models test',(){
      final json={
        "UserName":"Testing",
        "Password":"Test@123\$",
      };
      final model = UserModel.fromJson(json);
      expect(model.userName, "Testing");
      expect(model.password, "Test@123\$");
  }

  );
}