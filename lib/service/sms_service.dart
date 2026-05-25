// import 'package:flutter_sms/flutter_sms.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// class SmsService {
//
//   static Future<void> sendRegistrationSms({
//
//     required String mobileNo,
//     required String vehicleNo,
//
//   }) async {
//
//     try {
//
//       PermissionStatus permission =
//       await Permission.sms.request();
//
//       if (!permission.isGranted) {
//
//         print("SMS PERMISSION DENIED");
//
//         return;
//       }
//
//       String message =
//
//           "Dear User, your vehicle number "
//           "$vehicleNo has been successfully "
//           "registered. Cash payment of "
//           "Rs.130 has been received successfully.";
//
//       await sendSMS(
//
//         message: message,
//
//         recipients: [mobileNo],
//       );
//
//       print("SMS SENT");
//
//     } catch (e) {
//
//       print("SMS FAILED : $e");
//     }
//   }
// }