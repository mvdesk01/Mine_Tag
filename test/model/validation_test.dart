
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mine_tags/core/utils/validation_helper.dart';

void main(){

  group(
    'validation test',(){
      test('login username test',(){
        expect(ValidationHelper.isusernameValid("shreya"), false);
        expect(ValidationHelper.isusernameValid("cd03080"), true);
      },
      );
      test('login password test', (){
        expect(ValidationHelper.ispasswordValid(""), false);
        expect(ValidationHelper.ispasswordValid("shreya"), true);
      });
      test('locationlist test', (){
        expect(ValidationHelper.islocationListValid(""), false);
        expect(ValidationHelper.islocationListValid("ranchi"), true);
      });
      test('vehile number test', (){
        expect(ValidationHelper.isVehicleValid(" "), false);
        expect(ValidationHelper.isVehicleValid("jh096772"), true);
      });
      test('mobile number test', (){
        expect(ValidationHelper.isMobileValid(""), false);
        expect(ValidationHelper.isMobileValid("8340682181"), true);
        expect(ValidationHelper.hasmaxlength(10), true);
      });
      //test('', body)
  },
  );
}