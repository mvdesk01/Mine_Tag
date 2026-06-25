import 'package:url_launcher/url_launcher.dart';



class WhatsAppService {

  static Future<void> sendWhatsAppMessage({
    required String mobileNo,
    required String vehicleNo,
  }) async {

    String message =
        "Vehicle No $vehicleNo has been registered successfully.";

    final Uri whatsappUri = Uri.parse(
      "https://wa.me/91$mobileNo?text=${Uri.encodeComponent(message)}",
    );

    try {

      await launchUrl(
        whatsappUri,
        mode: LaunchMode.externalApplication,
      );

    } catch (e) {

      print("ERROR OPENING WHATSAPP : $e");
    }
  }
}
class WhatsAppService11111 {

  static Future<void> sendWhatsAppMessage({
    required String mobileNo,
    required String vehicleNo,
  }) async {

    String message =
        "Vehicle No $vehicleNo has been registered successfully.";

    String url =
        "https://wa.me/91$mobileNo?text=${Uri.encodeComponent(message)}";

    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {

      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

    } else {

      print("WhatsApp not installed");
    }
  }
}