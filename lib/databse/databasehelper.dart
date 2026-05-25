import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// class DBHelper {
//
//   static Database? _database;
//
//   static Future<Database> get database async {
//
//     if (_database != null) return _database!;
//
//     _database = await initDB();
//
//     return _database!;
//   }
//
//   static Future<Database> initDB() async {
//
//     String path = join(
//       await getDatabasesPath(),
//       'mine_tags.db',
//     );
//
//     return await openDatabase(
//
//       path,
//
//       version: 6,
//
//       // ===================================
//       // ON CREATE
//       // ===================================
//
//       onCreate: (db, version) async {
//
//         // ================================
//         // LOCATIONS TABLE
//         // ================================
//
//         await db.execute('''
//
//         CREATE TABLE locations(
//
//           locationId INTEGER PRIMARY KEY,
//
//           locationName TEXT
//
//         )
//
//         ''');
//
//         // ================================
//         // USERS TABLE
//         // ================================
//
//         await db.execute('''
//
//         CREATE TABLE users(
//
//           userName TEXT PRIMARY KEY,
//
//           password TEXT,
//
//           outMsg TEXT
//
//         )
//
//         ''');
//
//         // ================================
//         // VEHICLE REGISTRATION TABLE
//         // ================================
//
//         await db.execute('''
//
//         CREATE TABLE vehicle_registration(
//
//         localId INTEGER PRIMARY KEY AUTOINCREMENT,
//
//       regID TEXT ,
//
//       locationID TEXT,
//
//       vehicleNo TEXT,
//
//       mobileNo TEXT,
//
//       tagSerialNo TEXT,
//
//       documentID1 TEXT,
//
//       documentID2 TEXT,
//
//       documentID3 TEXT,
//
//       requestMode TEXT,
//
//       transactionAmt TEXT,
//
//       transactionID TEXT,
//
//       transactionDate TEXT,
//
//       latitude TEXT,
//
//       longitude TEXT,
//
//       status TEXT,
//
//       entryBy TEXT,
//
//       flag TEXT,
//
//       syncStatus TEXT,
//
//       outMsg TEXT
//
// )
//
//         ''');
//       },
//
//       // ===================================
//       // ON UPGRADE
//       // ===================================
//
//       onUpgrade:
//           (db, oldVersion, newVersion) async {
//
//         print(
//             "OLD VERSION : $oldVersion");
//
//         print(
//             "NEW VERSION : $newVersion");
//
//         // =====================================
//         // ADD locationID COLUMN
//         // =====================================
//
//         if (oldVersion < 3) {
//
//           await db.execute(
//
//             '''
//       ALTER TABLE vehicle_registration
//       ADD COLUMN locationID TEXT
//       ''',
//           );
//
//           print(
//               "locationID COLUMN ADDED");
//         }
//
//         // =====================================
//         // ADD flag COLUMN
//         // =====================================
//
//         if (oldVersion < 4) {
//
//           await db.execute(
//
//             '''
//       ALTER TABLE vehicle_registration
//       ADD COLUMN flag TEXT
//       ''',
//           );
//
//           print(
//               "flag COLUMN ADDED");
//         }
//
//         // =====================================
//         // ADD syncStatus COLUMN
//         // =====================================
//
//         if (oldVersion < 5) {
//
//           await db.execute(
//
//             '''
//       ALTER TABLE vehicle_registration
//       ADD COLUMN syncStatus TEXT
//       ''',
//           );
//
//           print(
//               "syncStatus COLUMN ADDED");
//         }
//         if (oldVersion < 6) {
//
//           await db.execute(
//
//             '''
//       ALTER TABLE vehicle_registration
//       ADD COLUMN localId INTEGER PRIMARY KEY AUTOINCREMENT
//       ''',
//           );
//
//           print(
//               "syncStatus COLUMN ADDED");
//         }
//       },
//     );
//   }
// }

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {

  static Database? _database;

  static Future<Database> get database async {

    if (_database != null) return _database!;

    _database = await initDB();

    return _database!;
  }

  static Future<Database> initDB() async {

    String path = join(
      await getDatabasesPath(),
      'mine_tags.db',
    );

    return await openDatabase(

      path,

      version: 6,

      // ===================================
      // ON CREATE
      // ===================================

      onCreate: (db, version) async {

        // ===================================
        // LOCATIONS TABLE
        // ===================================

        await db.execute('''

          CREATE TABLE locations(

            locationId INTEGER PRIMARY KEY,

            locationName TEXT

          )

        ''');

        // ===================================
        // USERS TABLE
        // ===================================

        await db.execute('''

          CREATE TABLE users(

            userName TEXT PRIMARY KEY,

            password TEXT,

            outMsg TEXT

          )

        ''');

        // ===================================
        // VEHICLE REGISTRATION TABLE
        // ===================================

        await db.execute('''

          CREATE TABLE vehicle_registration(

            localId INTEGER PRIMARY KEY AUTOINCREMENT,

            regID TEXT,

            locationID TEXT,

            vehicleNo TEXT,

            mobileNo TEXT,

            tagSerialNo TEXT,

            documentID1 TEXT,

            documentID2 TEXT,

            documentID3 TEXT,

            requestMode TEXT,

            transactionAmt TEXT,

            transactionID TEXT,

            transactionDate TEXT,

            latitude TEXT,

            longitude TEXT,

            status TEXT,

            entryBy TEXT,

            flag TEXT,

            syncStatus TEXT,

            outMsg TEXT

          )

        ''');
      },

      // ===================================
      // ON UPGRADE
      // ===================================

      onUpgrade:
          (db, oldVersion, newVersion) async {

        print("OLD VERSION : $oldVersion");

        print("NEW VERSION : $newVersion");

        // ===================================
        // locationID
        // ===================================

        if (oldVersion < 3) {

          await db.execute('''

            ALTER TABLE vehicle_registration
            ADD COLUMN locationID TEXT

          ''');

          print("locationID COLUMN ADDED");
        }

        // ===================================
        // flag
        // ===================================

        if (oldVersion < 4) {

          await db.execute('''

            ALTER TABLE vehicle_registration
            ADD COLUMN flag TEXT

          ''');

          print("flag COLUMN ADDED");
        }

        // ===================================
        // syncStatus
        // ===================================

        if (oldVersion < 5) {

          await db.execute('''

            ALTER TABLE vehicle_registration
            ADD COLUMN syncStatus TEXT

          ''');

          print("syncStatus COLUMN ADDED");
        }

        // ===================================
        // localId migration
        // ===================================

        if (oldVersion < 6) {

          // ===================================
          // CREATE NEW TABLE
          // ===================================

          await db.execute('''

            CREATE TABLE vehicle_registration_new(

              localId INTEGER PRIMARY KEY AUTOINCREMENT,

              regID TEXT,

              locationID TEXT,

              vehicleNo TEXT,

              mobileNo TEXT,

              tagSerialNo TEXT,

              documentID1 TEXT,

              documentID2 TEXT,

              documentID3 TEXT,

              requestMode TEXT,

              transactionAmt TEXT,

              transactionID TEXT,

              transactionDate TEXT,

              latitude TEXT,

              longitude TEXT,

              status TEXT,

              entryBy TEXT,

              flag TEXT,

              syncStatus TEXT,

              outMsg TEXT

            )

          ''');

          // ===================================
          // COPY OLD DATA
          // ===================================

          await db.execute('''

            INSERT INTO vehicle_registration_new(

              regID,
              locationID,
              vehicleNo,
              mobileNo,
              tagSerialNo,
              documentID1,
              documentID2,
              documentID3,
              requestMode,
              transactionAmt,
              transactionID,
              transactionDate,
              latitude,
              longitude,
              status,
              entryBy,
              flag,
              syncStatus,
              outMsg

            )

            SELECT

              regID,
              locationID,
              vehicleNo,
              mobileNo,
              tagSerialNo,
              documentID1,
              documentID2,
              documentID3,
              requestMode,
              transactionAmt,
              transactionID,
              transactionDate,
              latitude,
              longitude,
              status,
              entryBy,
              flag,
              syncStatus,
              outMsg

            FROM vehicle_registration

          ''');

          // ===================================
          // DROP OLD TABLE
          // ===================================

          await db.execute(
            'DROP TABLE vehicle_registration',
          );

          // ===================================
          // RENAME NEW TABLE
          // ===================================

          await db.execute('''

            ALTER TABLE vehicle_registration_new
            RENAME TO vehicle_registration

          ''');

          print("localId migration completed");
        }
      },
    );
  }
}