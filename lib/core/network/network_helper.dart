import 'package:dio/dio.dart';

class NetworkHelper {

  static Future<bool> hasInternet() async {

    try {

      final response = await Dio().get(
        "https://www.google.com",
        options: Options(
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      return response.statusCode == 200;

    } catch (e) {

      return false;
    }
  }
}




// import 'dart:io';
// import 'package:connectivity_plus/connectivity_plus.dart';
//
// class NetworkHelper {
//
//   static Future<bool> hasInternet() async {
//
//     try {
//
//       final connectivity =
//       await Connectivity().checkConnectivity();
//
//       if (connectivity == ConnectivityResult.none) {
//         return false;
//       }
//
//       final result =
//       await InternetAddress.lookup(
//         'google.com',
//       );
//
//       return result.isNotEmpty &&
//           result.first.rawAddress.isNotEmpty;
//
//     } catch (_) {
//
//       return false;
//     }
//   }
// }