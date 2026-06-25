

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/features/dashboard/data/models/dashboard_model.dart';

void main() {

  test(
    "dashboard fromjson response",(){
      final json={
        "UserName":"testing",
        "CashCnt":"2",
        "OnlineCnt":"1",
        "TotalCnt":"3",
        "CashAmt":"260",
        "OnlineAmt":"130",
        "TotalAmt":"390"
      };
      final model = DashboardModel.fromJson(json);
      expect(model.UserName, "testing");
      expect(model.cascnt,"2");
      expect(model.onlinecnt, "1");
      expect(model.TotalCnt, "3");
      expect(model.CashAmt,"260");
      expect(model.onlineamt, "130");
      expect(model.totalamt, "390");

  }
  );

}