import 'package:flutter/material.dart';
import 'package:mine_tags/features/vehicle_registration/data/datasources/registration_local_datasource.dart';
import 'package:mine_tags/core/sync/offline_sync_service.dart';

class SyncManager {

  // =====================================
  // PENDING COUNT
  // =====================================

  static ValueNotifier<int>pendingCountNotifier = ValueNotifier<int>(0);

  // =====================================
  // SYNCING STATE
  // =====================================

  static ValueNotifier<bool>syncingNotifier = ValueNotifier<bool>(false);

  static ValueNotifier<int>dashboardRefreshNotifier = ValueNotifier<int>(0);

  // =====================================
  // UPDATE COUNT
  // =====================================

  static Future<void>
  refreshPendingCount() async {

    final localService = VehicleRegistrationLocalService();


    final pendingList = await localService.getPendingRegistrations();

    pendingCountNotifier.value = pendingList.length;

    print(
        "UPDATED PENDING COUNT : "
            "${pendingList.length}");
  }

  // =====================================
  // START BACKGROUND SYNC
  // =====================================

  static Future<void>
  startBackgroundSync() async {

    if (syncingNotifier.value) return;

    syncingNotifier.value = true;

    try {

      await OfflineSyncService.syncPendingData();

      await refreshPendingCount();
      dashboardRefreshNotifier.value++;

    } catch (e) {

      print("SYNC ERROR : $e");

    }
    finally {

      syncingNotifier.value = false;
    }
  }
}