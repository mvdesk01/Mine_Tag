

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/find_locale.dart';

import '../../lib/features/auth/data/models/location_model.dart';

void main(){

  test(
    'location models test',(){
      final json = {
        "LocationID":6,
        "LocationName": "Ranchi",
      };
      final model = LocationModel.fromJson(json);
      expect(model.locationID, 6);
      expect(model.locationName, "Ranchi");

  }

  );

}