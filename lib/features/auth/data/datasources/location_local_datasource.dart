import 'package:mine_tags/core/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

import '../models/location_model.dart';

class LocationLocalService {

  Future<void> insertLocations(
      List<LocationModel> locations) async {

    final db = await DBHelper.database;

    Batch batch = db.batch();

    for (var location in locations) {

      batch.insert(
        'locations',
        {
          'locationId': location.locationID,
          'locationName': location.locationName,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit();
  }

  Future<List<LocationModel>> getLocations() async {

    final db = await DBHelper.database;

    final result = await db.query('locations');

    return result.map((json) {

      return LocationModel(
        locationID: json['locationId'] as int,
        locationName: json['locationName'] as String,
      );

    }).toList();
  }

  Future<void> clearLocations() async {

    final db = await DBHelper.database;

    await db.delete('locations');
  }
}