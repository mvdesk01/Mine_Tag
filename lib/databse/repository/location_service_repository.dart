


import 'package:mine_tags/databse/qlite_service/location_sqlite.dart';
import 'package:mine_tags/model/location_model.dart';
import 'package:mine_tags/model/location_service.dart';
import 'package:mine_tags/service/network_helper.dart';

class LocationRepository {

  final LocationService apiService = LocationService();

  final LocationLocalService localService =
  LocationLocalService();

  Future<List<LocationModel>> getLocations() async {

    // =====================================
    // STEP 1 : GET LOCAL DATA
    // =====================================

    List<LocationModel> localData =
    await localService.getLocations();

    // =====================================
    // STEP 2 : CHECK INTERNET
    // =====================================

    bool hasInternet =
    await NetworkHelper.hasInternet();

    // =====================================
    // STEP 3 : IF INTERNET AVAILABLE
    // =====================================

    if (hasInternet) {

      try {

        final apiData =
        await apiService.getLocations();

        // CLEAR OLD DATA
        await localService.clearLocations();

        // SAVE NEW DATA
        await localService.insertLocations(apiData);

        print("API DATA SAVED TO SQLITE");

        return apiData;

      } catch (e) {

        print("API FAILED, USING SQLITE");

        return localData;
      }
    }

    // =====================================
    // STEP 4 : NO INTERNET
    // =====================================

    print("NO INTERNET, USING SQLITE");

    return localData;
  }
}