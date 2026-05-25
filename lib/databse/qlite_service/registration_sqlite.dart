// ==========================================
// vehicle_registration_local_service.dart
// ==========================================

import 'package:mine_tags/databse/databasehelper.dart';
import 'package:mine_tags/model/registration_model.dart';
import 'package:mine_tags/service/sync_manager.dart';
import 'package:sqflite/sqflite.dart';

// class VehicleRegistrationLocalService {
//
//   // ======================================
//   // SAVE OFFLINE REGISTRATION
//   // ======================================
//
//   Future<void> saveRegistration(
//
//       VehicleRegistrationModel model) async {
//
//     final db = await DBHelper.database;
//
//     await db.insert(
//
//       'vehicle_registration',
//
//       model.toMap(),
//
//       conflictAlgorithm:
//       ConflictAlgorithm.replace,
//     );
//   }
//
//   // ======================================
//   // GET PENDING REGISTRATIONS
//   // ======================================
//
//   Future<List<VehicleRegistrationModel>>
//   getPendingRegistrations() async {
//
//     final db = await DBHelper.database;
//
//     final result = await db.query(
//       'vehicle_registration',
//
//       where: 'syncStatus = ?',
//       whereArgs: ['P'],
//     );
//
//     return result.map((json) {
//
//       return VehicleRegistrationModel(
//
//         regID:
//         json['regID'].toString(),
//
//         locationID: json['LocationID'].toString(),
//
//         vehicleNo:
//         json['vehicleNo'].toString(),
//
//         mobileNo:
//         json['mobileNo'].toString(),
//
//         tagSerialNo:
//         json['tagSerialNo'].toString(),
//
//         documentID1:
//         json['documentID1'].toString(),
//
//         documentID2:
//         json['documentID2'].toString(),
//
//         documentID3:
//         json['documentID3'].toString(),
//
//         requestMode:
//         json['requestMode'].toString(),
//
//         transactionAmt:
//         json['transactionAmt'].toString(),
//
//         transactionID:
//         json['transactionID'].toString(),
//
//         transactionDate:
//         json['transactionDate'].toString(),
//
//         latitude:
//         json['latitude'].toString(),
//
//         longitude:
//         json['longitude'].toString(),
//
//         status:
//         json['status'].toString(),
//
//         entryBy:
//         json['entryBy'].toString(),
//
//         flag: json['Flag'].toString(),
//
//         outMsg:
//         json['outMsg']?.toString(),
//       );
//
//     }).toList();
//   }
//
//   Future<void> markAsSynced(
//       String regID) async {
//
//     final db = await DBHelper.database;
//
//     await db.update(
//
//       'vehicle_registration',
//
//       {
//         'syncStatus': 'Y',
//       },
//
//       where: 'regID = ?',
//
//       whereArgs: [regID],
//     );
//
//     print(
//         "REGISTRATION MARKED AS SYNCED");
//   }
//
// }

class VehicleRegistrationLocalService {

  // ======================================
  // SAVE OFFLINE REGISTRATION
  // ======================================

  Future<void> saveRegistration(

      VehicleRegistrationModel model) async {

    final db = await DBHelper.database;

    print(
        "SAVING REGISTRATION IN SQLITE");

    print(
        "SYNC STATUS : "
            "${model.syncStatus}");

    await db.insert(

      'vehicle_registration',

      model.toMap(),

      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );

    print(
        "REGISTRATION SAVED OFFLINE");
    await SyncManager
        .refreshPendingCount();
  }

  // ======================================
  // GET PENDING REGISTRATIONS
  // ======================================

  Future<List<VehicleRegistrationModel>>
  getPendingRegistrations() async {

    final db = await DBHelper.database;

    print(
        "FETCHING PENDING REGISTRATIONS");

    final result = await db.query(

      'vehicle_registration',

      where: 'syncStatus = ?',

      whereArgs: ['P'],
    );

    print(
        "PENDING COUNT : "
            "${result.length}");

    return result.map((json) {

      print(
          "PENDING ITEM : $json");

      return VehicleRegistrationModel(
        localId: json['localId'] as int?,

        regID:
        json['regID'].toString(),

        locationID:
        json['locationID'].toString(),

        vehicleNo:
        json['vehicleNo'].toString(),

        mobileNo:
        json['mobileNo'].toString(),

        tagSerialNo:
        json['tagSerialNo'].toString(),

        documentID1:
        json['documentID1'].toString(),

        documentID2:
        json['documentID2'].toString(),

        documentID3:
        json['documentID3'].toString(),

        requestMode:
        json['requestMode'].toString(),

        transactionAmt:
        json['transactionAmt'].toString(),

        transactionID:
        json['transactionID'].toString(),

        transactionDate:
        json['transactionDate'].toString(),

        latitude:
        json['latitude'].toString(),

        longitude:
        json['longitude'].toString(),

        status:
        json['status'].toString(),

        entryBy:
        json['entryBy'].toString(),

        flag:
        json['flag'].toString(),

        syncStatus:
        json['syncStatus'].toString(),

        outMsg:
        json['outMsg']?.toString(),
      );

    }).toList();
  }

  // ======================================
  // MARK AS SYNCED
  // ======================================

  //Future<void> markAsSynced(String regID) async {
    Future<void> markAsSynced(int localId) async{
    final db = await DBHelper.database;

    print(
        "MARKING AS SYNCED");

    print(
        "REG ID : $localId");

    await db.update(

      'vehicle_registration',

      {
        'syncStatus': 'Y',
      },

     // where: 'regID = ?',
      where: 'localId = ?',


      whereArgs: [localId],
    );

    print(
        "REGISTRATION MARKED AS SYNCED");
    await SyncManager
        .refreshPendingCount();
  }
}