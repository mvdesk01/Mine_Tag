
import 'package:flutter_test/flutter_test.dart';
import 'package:mine_tags/features/vehicle_registration/data/models/registration_model.dart';

void main(){

  test('registration models test', (){
    final json={
      "RegID":"0",
      "LocationID":"2",
      "VehicleNo":"test1234",
      "MobileNo":"8340682181",
      "TagSerialNo":"ghjk7890",
      "DocumentID1":"gdjdshd7262543",
      "DocumentID2":"ghshshy6353822",
      "DocumentID3":"optional",
      "RequestMode":"test",
      "TransactionAmt":"130",
      "TransactionID":"no",
      "TransactionDate":"27/05/2026",
      "Latitude":"18.73",
      "Longitude":"17.33",
      "Status":"P",
      "EntryBy":"Testing",
      "Flag":"i",
    };
    final model = VehicleRegistrationModel.fromJson(json);
    expect(model.regID, "0");
  }
  );
}