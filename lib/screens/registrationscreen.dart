
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mine_tags/screens/paymentscreen.dart';
import 'package:mine_tags/screens/qrscanner.dart';
import 'package:path_provider/path_provider.dart';

class Registrationscreen extends StatefulWidget {
  const Registrationscreen({super.key});

  @override
  State<Registrationscreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<Registrationscreen> {
  final TextEditingController vehicleController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController qrController = TextEditingController();

  final String dummyVehicle = "JH123456";
  final String dummyMobile = "8340682181";

  double? latitude;
  double? longitude;

  bool showQrSection = false;

  List<File?> images = [null, null, null];
  final ImagePicker picker = ImagePicker();

  List<File> compressedImages = [];

  String? selectedPayment;

  @override
  void initState() {
    super.initState();

    vehicleController.addListener(checkValidation);
    mobileController.addListener(checkValidation);

    getCurrentLocation();
  }

  void checkValidation() {
    bool isMatched =
        vehicleController.text.trim() == dummyVehicle &&
            mobileController.text.trim() == dummyMobile;

    setState(() {
      showQrSection = isMatched;
    });
  }
  Future<void> getCurrentLocation() async {

    bool serviceEnabled;
    LocationPermission permission;

    // Check if location service is enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      showMessage("Please enable location services");
      return;
    }

    // Check permission
    permission = await Geolocator.checkPermission();

    // Ask permission
    if (permission == LocationPermission.denied) {

      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        showMessage("Location permission denied");
        return;
      }
    }

    // Permanently denied
    if (permission == LocationPermission.deniedForever) {
      showMessage(
        "Location permission permanently denied",
      );
      return;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {

      latitude = position.latitude;
      longitude = position.longitude;

    });

    print("Latitude: $latitude");
    print("Longitude: $longitude");
  }

  Future<void> showImagePickerOptions(int index) async {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [

              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Capture Photo"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera, index);
                },
              ),

              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Upload Photo"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery, index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> openQrScanner() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QrScannerScreen(
          onScan: (value) {
            setState(() {
              qrController.text = value;
            });
          },
        ),
      ),
    );
  }

  Future<void> pickImage(ImageSource source, int index) async {

    // Opens Camera / Gallery
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    // If user cancels
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    // Check image size
    int imageSize = await imageFile.length();

    double imageSizeMB = imageSize / (1024 * 1024);

    // Validation for 2 MB
    if (imageSizeMB > 2) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Image should not exceed 2 MB",
          ),
        ),
      );

      return;
    }

    // Compress image
    final compressedFile =
    await FlutterImageCompress.compressAndGetFile(
      imageFile.absolute.path,
      "${imageFile.path}_compressed.jpg",
      quality: 60,
    );

    if (compressedFile == null) return;

    // Final compressed image
    File finalImage = File(compressedFile.path);

    // Store image
    setState(() {

      images[index] = finalImage;

      // Store compressed images for future API usage
      if (!compressedImages.contains(finalImage)) {
        compressedImages.add(finalImage);
      }
    });
  }

  int get uploadedImagesCount {
    return images.where((e) => e != null).length;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


  void confirmRegistration() {
    if (uploadedImagesCount < 2) {
      showMessage("Please upload minimum 2 images");
      return;
    }

    if (selectedPayment == null) {
      showMessage("Please select payment method");
      return;
    }

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text("Success"),
          content: const Text("Registration Complete"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )
          ],
        );
      },
    );
  }

  Widget buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade100,
        hintText: hint,

        prefixIcon: Icon(icon),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildImageBox(int index) {
    return GestureDetector(
      onTap: () {
        showImagePickerOptions(index);
      },
      child: Container(
        height: 105,
        width: 105,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: images[index] == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.camera_alt_outlined,
              size: 32,
            ),
            SizedBox(height: 10),
            Text(
              "Capture",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            images[index]!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        )
      ),
    );
  }

  Widget paymentTile(String title, IconData icon) {
    bool isSelected = selectedPayment == title;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedPayment = title;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.shade50
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? Colors.blue
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 34,
                color: isSelected
                    ? Colors.blue
                    : Colors.black54,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.blue
                      : Colors.black87,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Registration",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Vehicle Registration",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Fill all details carefully",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 30),

              buildTextField(
                hint: "Enter Vehicle Registration Number",
                icon: Icons.directions_car_outlined,
                controller: vehicleController,
              ),

              const SizedBox(height: 18),

              buildTextField(
                hint: "Enter Mobile Number",
                icon: Icons.phone_outlined,
                controller: mobileController,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 28),

              if (showQrSection) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: const [
                          Icon(Icons.qr_code_scanner),
                          SizedBox(width: 10),
                          Text(
                            "QR Verification",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: openQrScanner,
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Scan QR",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        hint: "Scanned QR Number",
                        icon: Icons.qr_code,
                        controller: qrController,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],

              const Text(
                "Upload Vehicle Photos",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Minimum 2 photos required",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  buildImageBox(0),
                  buildImageBox(1),
                  buildImageBox(2),
                ],
              ),

              const SizedBox(height: 35),

              // if (uploadedImagesCount >= 2) ...[
              //   const Text(
              //     "Payment Method",
              //     style: TextStyle(
              //       fontSize: 19,
              //       fontWeight: FontWeight.w600,
              //     ),
              //   ),
              //
              //   const SizedBox(height: 18),
              //
              //   Row(
              //     children: [
              //       paymentTile(
              //         "Offline",
              //         Icons.payments_outlined,
              //       ),
              //       const SizedBox(width: 14),
              //       paymentTile(
              //         "Online",
              //         Icons.account_balance_wallet_outlined,
              //       ),
              //     ],
              //   ),
              // ],
              if (uploadedImagesCount >= 2) ...[
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: confirmRegistration,
                    child: const Text(
                      "Proceed To Payment",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 40),


            ],
          ),
        ),
      ),
    );
  }
}
