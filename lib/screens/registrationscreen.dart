
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mine_tags/model/dashboard_service.dart';
import 'package:mine_tags/screens/loginscreen.dart';
import 'package:mine_tags/screens/paymentscreen.dart';
import 'package:mine_tags/screens/qrscanner.dart';
import 'package:mine_tags/service/MyColors.dart';
import 'package:mine_tags/service/session_manager.dart';
import 'package:mine_tags/service/sync_manager.dart';
import 'package:path_provider/path_provider.dart';

class Registrationscreen extends StatefulWidget {
  const Registrationscreen({super.key});

  @override
  State<Registrationscreen> createState() => _RegisterScreenState();
}

/*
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
  final Color darkText = const Color(0xFF1E293B);
  String totalCount = "0";
  String offlineCount = "0";
  String onlineCount = "0";
  String totalamout = "0";
  final DashboardService dashboardService = DashboardService();
  late VoidCallback dashboardListener;

  @override
  void initState() {
    super.initState();

    SyncManager.refreshPendingCount();

    vehicleController.addListener(checkValidation);
    mobileController.addListener(checkValidation);

    getCurrentLocation();
    loadDashboardData();

    dashboardListener = () {

      loadDashboardData();
    };

    SyncManager.dashboardRefreshNotifier
        .addListener(
      dashboardListener,
    );
  }




  void checkValidation() {
    String vehicalnumber = vehicleController.text.trim();
    String mobilenumber = mobileController.text.trim();
    bool isMatched =
        vehicleController.text.trim() == vehicalnumber &&
            mobileController.text.trim() == mobilenumber;

    setState(() {
      showQrSection = isMatched;
    });
  }

  @override
  void dispose() {

    SyncManager.dashboardRefreshNotifier
        .removeListener(
      dashboardListener,
    );

    vehicleController.dispose();
    mobileController.dispose();
    qrController.dispose();

    super.dispose();
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showMessage("Please enable location services");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        showMessage("Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showMessage("Location permission permanently denied");
      return;
    }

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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_rounded, color: MyColors.primaryColor),
                title: const Text("Capture Photo", style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera, index);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_size_select_actual_rounded, color: MyColors.primaryColor),
                title: const Text("Upload Photo", style: TextStyle(fontWeight: FontWeight.w500)),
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

  Future<String> convertImageToHex(File imageFile) async {
    List<int> bytes = await imageFile.readAsBytes();
    String hexString = bytes.map((byte) {
      return byte.toRadixString(16).padLeft(2, '0');
    }).join();
    return hexString.toUpperCase();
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
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (pickedFile == null) return;
    File imageFile = File(pickedFile.path);
    int imageSize = await imageFile.length();
    double imageSizeMB = imageSize / (1024 * 1024);
    if (imageSizeMB > 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image should not exceed 2 MB")),
      );
      return;
    }
    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      imageFile.absolute.path,
      "${imageFile.path}_compressed.jpg",
      quality: 60,
    );

    if (compressedFile == null) return;
    File finalImage = File(compressedFile.path);
    setState(() {
      images[index] = finalImage;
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

  Future<void> confirmRegistration() async {
    if (uploadedImagesCount < 2) {
      showMessage("Please upload minimum 2 images");
      return;
    }
    if (qrController.text.trim().isEmpty) {
      showMessage("Please scan QR");
      return;
    }
    if (latitude == null || longitude == null) {
      showMessage("Location not found");
      return;
    }

    try {
      String documentID1 = await convertImageToHex(images[0]!);
      String documentID2 = await convertImageToHex(images[1]!);
      String? documentID3;
      if (images[2] != null) {
        documentID3 = await convertImageToHex(images[2]!);
      }

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            vehicleNo: vehicleController.text.trim(),
            mobileNo: mobileController.text.trim(),
            tagSerialNo: qrController.text.trim(),
            documentID1: documentID1,
            documentID2: documentID2,
            documentID3: documentID3,
            latitude: latitude!,
            longitude: longitude!,
          ),
        ),
      );
      if (result == true) {
        clearForm();

        await loadDashboardData();
      }
    } catch (e) {
      print("IMAGE CONVERSION ERROR : $e");
      showMessage("Something went wrong");
    }
  }

  void clearForm() {
    vehicleController.clear();
    mobileController.clear();
    qrController.clear();
    setState(() {
      images = [null, null, null];
      compressedImages.clear();
      showQrSection = false;
    });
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
      style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        prefixIcon: Icon(icon, color: MyColors.primaryColor, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MyColors.primaryColor, width: 1.5),
        ),
      ),
    );
  }
///in use
*/
/*
  Widget buildImageBox(int index) {
    return GestureDetector(
      onTap: () {
        showImagePickerOptions(index);
      },
      child: Container(
        height: 90,
        width: 90,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: images[index] == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              color: MyColors.primaryColor,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              "Add Image",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            )
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.file(
            images[index]!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
*/
/*

  Widget buildImageBox(int index) {

    bool isLocked = false;

    // =========================================
    // SEQUENTIAL VALIDATION
    // =========================================

    if (index == 1 && images[0] == null) {
      isLocked = true;
    }

    if (index == 2 && images[0] == null) {
      isLocked = true;
    }

    return GestureDetector(

      onTap: () {

        // =====================================
        // BLOCK NEXT IMAGE
        // =====================================

        if (isLocked) {

          showMessage(
            "Please upload previous image first",
          );

          return;
        }

        // =====================================
        // PICK IMAGE
        // =====================================

        if (images[index] == null) {

          showImagePickerOptions(index);

        } else {

          // =====================================
          // IMAGE PREVIEW + DELETE
          // =====================================

          showModalBottomSheet(

            context: context,

            backgroundColor: Colors.white,

            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),

            builder: (_) {

              return SafeArea(

                child: Padding(

                  padding: const EdgeInsets.all(16),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        height: 4,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      const SizedBox(height: 20),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          images[index]!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: () {

                            Navigator.pop(context);

                            setState(() {

                              images[index] = null;

                              compressedImages.clear();
                                for (var image in images) {

                                if (image != null) {
                                  compressedImages.add(image);
                                }
                                }
                            });
                          },

                          icon: const Icon(Icons.delete_outline),

                          label: const Text(
                            "Delete Image",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              );
            },
          );
        }
      },

      child: Opacity(

        opacity: isLocked ? 0.5 : 1,
        child: AspectRatio(

          aspectRatio: 1,

        child: Container(

          // width: MediaQuery.of(context).size.width * 0.25,
          // height: MediaQuery.of(context).size.width * 0.25,

          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isLocked
                  ? Colors.grey.shade300
                  : Colors.grey.shade200,
            ),
          ),

          child: images[index] == null

              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(
                isLocked
                    ? Icons.lock_outline_rounded
                    : Icons.add_a_photo_outlined,
                color: isLocked
                    ? Colors.grey
                    : MyColors.primaryColor,
                size: 24,
              ),

              const SizedBox(height: 6),

              Text(

                isLocked
                    ? "Locked"
                    : "Add Image",

                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          )

              : Stack(

            children: [

              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.file(
                  images[index]!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),

              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light background foundation
      appBar: AppBar(
        elevation: 0,
        backgroundColor: MyColors.primaryColor, // Matching top dark color segment
        centerTitle: true,
        title:  Text(
          "Registration",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: MediaQuery.of(context).size.width < 360 ? 24 : 30,
          ),
        ),
        actions: [
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // ==========================================
          // TOP BACKGROUND SEGMENT (Primary Color Square with rounded corners)
          // ==========================================
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: MyColors.primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
          ),

          // ==========================================
          // ENHANCED UI FORM CONTAINER
          // ==========================================
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.04,
                  ),
            const SizedBox(height: 15),

// ==========================================
// DASHBOARD STATS BOXES
// ==========================================

            GridView.count(

              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              crossAxisCount: 2,

              crossAxisSpacing: 12,
              mainAxisSpacing: 12,

              childAspectRatio: 1.7,

              children: [

                buildDashboardCard(
                  title: "Total Count",
                  count: totalCount.toString(),
                  icon: Icons.dashboard_rounded,
                  color: const Color(0xFF2563EB),
                ),

                buildDashboardCard(
                  title: "Cash",
                  count: offlineCount.toString(),
                  icon: Icons.cloud_off_rounded,
                  color: const Color(0xFFF59E0B),
                ),

                buildDashboardCard(
                  title: "Online",
                  count: onlineCount.toString(),
                  icon: Icons.cloud_done_rounded,
                  color: const Color(0xFF10B981),
                ),

                buildDashboardCard(
                  title: "Total Amount",
                  count: totalamout.toString(),
                  icon: Icons.app_registration_rounded,
                  color: const Color(0xFF7C3AED),
                ),
              ],
            ),

            const SizedBox(height: 20),
                  // Floating Interactive Content Dashboard Card
                  Card(
                    color: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width < 360 ? 16 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Vehicle Details",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: darkText,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          buildTextField(
                            hint: "Vehicle Registration Number",
                            icon: Icons.directions_car_outlined,
                            controller: vehicleController,
                          ),
                          const SizedBox(height: 16),
                          buildTextField(
                            hint: "Mobile Number",
                            icon: Icons.phone_outlined,
                            controller: mobileController,
                            keyboardType: TextInputType.phone,
                          ),

                          // Dynamic QR segment integration logic
                          if (showQrSection) ...[
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.qr_code_scanner_rounded, color: MyColors.primaryColor, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        "QR Verification",
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: darkText),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: MyColors.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: openQrScanner,
                                      icon: const Icon(Icons.qr_code_scanner, size: 18),
                                      label: const Text("Scan QR Code", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  buildTextField(
                                    hint: "Scanned QR Number",
                                    icon: Icons.qr_code_rounded,
                                    controller: qrController,
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),
                          Text(
                            "Upload Documentation",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: darkText),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Minimum of 2 photographs are required to proceed",
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [

                              Expanded(
                                child: buildImageBox(0),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: buildImageBox(1),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: buildImageBox(2),
                              ),
                            ],
                          ),

                          // Dynamic payment / submission pipeline triggers
                          if (uploadedImagesCount >= 2) ...[
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: MyColors.primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: confirmRegistration,
                                child: const Text(
                                  "Proceed To Payment",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: MyColors.primaryColor,
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Menu",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              ValueListenableBuilder<int>(
                valueListenable:
                SyncManager.pendingCountNotifier,

                builder: (context, count, _) {

                  return ValueListenableBuilder<bool>(

                    valueListenable:
                    SyncManager.syncingNotifier,

                    builder: (context, syncing, _) {

                      return ListTile(

                        leading: Stack(

                          alignment: Alignment.center,

                          children: [

                            // AnimatedRotation(
                            //
                            //   turns:
                            //   syncing ? 1 : 0,
                            //
                            //   duration:
                            //   const Duration(
                            //       seconds: 1),
                            //
                            //   child: Icon(
                            //
                            //     syncing
                            //         ? Icons.sync_rounded
                            //         : Icons.sync_problem_rounded,
                            //
                            //     color:
                            //     syncing
                            //         ? Colors.green
                            //         : MyColors.primaryColor,
                            //   ),
                            // ),

                            TweenAnimationBuilder<double>(

                              tween: Tween(
                                begin: 0,
                                end: syncing ? 1 : 0,
                              ),

                              duration: const Duration(seconds: 1),

                              builder: (context, value, child) {

                                return Transform.rotate(

                                  angle: value * 6.3,

                                  child: child,
                                );
                              },

                              child: Icon(

                                syncing
                                    ? Icons.sync_rounded
                                    : Icons.sync_problem_rounded,

                                color:
                                syncing
                                    ? Colors.green
                                    : MyColors.primaryColor,
                              ),
                            ),

                            if (count > 0)

                              Positioned(

                                right: 0,
                                top: 0,

                                child: Container(

                                  padding:
                                  const EdgeInsets.all(4),

                                  decoration:
                                  const BoxDecoration(

                                    color: Colors.red,

                                    shape: BoxShape.circle,
                                  ),

                                  child: Text(

                                    count.toString(),

                                    style: const TextStyle(

                                      color: Colors.white,

                                      fontSize: 10,

                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        title: Text(

                          syncing
                              ? "Syncing Offline Data..."
                              : "Offline Pending Data",

                          style: const TextStyle(

                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        subtitle: Text(

                          count == 0
                              ? "All data synced"
                              : "$count item(s) pending",

                          style: TextStyle(

                            color:
                            count == 0
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const Divider(),

              // ======================================
              // LOGOUT
              // ======================================

              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color:MyColors.primaryColor
                  ,
                ),
                title: const Text(
                  "Logout",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {

                  await SessionManager().logout();

                  if (!mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(),
                    ),
                        (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget buildDashboardCard({

    required String title,
    required String count,
    required IconData icon,
    required Color color,

  }) {

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Row(

            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

            children: [

              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 25,
                  color: color,
                ),
              ),
            ],
          ),

          Text(
            count,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadDashboardData() async {

    try {

      String? username = await SessionManager().getUsername();

      final result =
      await dashboardService.getDashboardDetails(
        username: username ?? '',
      );

      if (result.isNotEmpty) {

        final data = result.first;
        //print("data $data");

        setState(() {

          totalCount = data.TotalCnt;

          offlineCount = data.CashAmt;
          onlineCount = data.onlineamt;

          totalamout = data.totalamt;

        });
      }

    } catch (e) {

      print(
        "DASHBOARD ERROR : $e",
      );
    }
  }
}
*/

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
  final Color darkText = const Color(0xFF1E293B);
  String totalCount = "0";
  String cashcount ="0";
  String onlinecount = "0";
  String offlineamt = "0";
  String onlineamt = "0";
  String totalamout = "0";
  final DashboardService dashboardService = DashboardService();
  late VoidCallback dashboardListener;
  bool isDashboardExpanded = true;
  String? username="";

  @override
  void initState() {
    super.initState();

    SyncManager.refreshPendingCount();

    vehicleController.addListener(checkValidation);
    mobileController.addListener(checkValidation);

    getCurrentLocation();
    loadDashboardData();

    dashboardListener = () {

      loadDashboardData();
    };

    SyncManager.dashboardRefreshNotifier
        .addListener(
      dashboardListener,
    );
  }




  void checkValidation() {
    String vehicalnumber = vehicleController.text.trim();
    String mobilenumber = mobileController.text.trim();
    bool isMatched =
        vehicleController.text.trim() == vehicalnumber &&
            mobileController.text.trim() == mobilenumber;

    setState(() {
      showQrSection = isMatched;
    });
  }

  @override
  void dispose() {

    SyncManager.dashboardRefreshNotifier
        .removeListener(
      dashboardListener,
    );

    vehicleController.dispose();
    mobileController.dispose();
    qrController.dispose();

    super.dispose();
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showMessage("Please enable location services");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        showMessage("Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showMessage("Location permission permanently denied");
      return;
    }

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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_rounded, color: MyColors.primaryColor),
                title: const Text("Capture Photo", style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera, index);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_size_select_actual_rounded, color: MyColors.primaryColor),
                title: const Text("Upload Photo", style: TextStyle(fontWeight: FontWeight.w500)),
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

  Future<String> convertImageToHex(File imageFile) async {
    List<int> bytes = await imageFile.readAsBytes();
    String hexString = bytes.map((byte) {
      return byte.toRadixString(16).padLeft(2, '0');
    }).join();
    return hexString.toUpperCase();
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
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (pickedFile == null) return;
    File imageFile = File(pickedFile.path);
    int imageSize = await imageFile.length();
    double imageSizeMB = imageSize / (1024 * 1024);
    if (imageSizeMB > 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image should not exceed 2 MB")),
      );
      return;
    }
    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      imageFile.absolute.path,
      "${imageFile.path}_compressed.jpg",
      quality: 60,
    );

    if (compressedFile == null) return;
    File finalImage = File(compressedFile.path);
    setState(() {
      images[index] = finalImage;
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

  Future<void> confirmRegistration() async {
    if(vehicleController.text.trim().isEmpty){
      showMessage("Please Enter Vehicle Registration Number");
      return;
    }
    if(mobileController.text.trim().isEmpty){
      showMessage("Please Enter Mobile Number");
      return;
    }
    if(mobileController.text.length != 10 ){
      showMessage("Please Enter Correct Mobile Number");
      return;
    }

    if (uploadedImagesCount < 2) {
      showMessage("Please upload minimum 2 images");
      return;
    }
    if (qrController.text.trim().isEmpty) {
      showMessage("Please scan QR");
      return;
    }
    if (latitude == null || longitude == null) {
      showMessage("Location not found");
      return;
    }

    try {
      String documentID1 = await convertImageToHex(images[0]!);
      String documentID2 = await convertImageToHex(images[1]!);
      String? documentID3;
      if (images[2] != null) {
        documentID3 = await convertImageToHex(images[2]!);
      }

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            vehicleNo: vehicleController.text.trim(),
            mobileNo: mobileController.text.trim(),
            tagSerialNo: qrController.text.trim(),
            documentID1: documentID1,
            documentID2: documentID2,
            documentID3: documentID3,
            latitude: latitude!,
            longitude: longitude!,
          ),
        ),
      );
      if (result == true) {
        clearForm();

        await loadDashboardData();
      }
    } catch (e) {
      print("IMAGE CONVERSION ERROR : $e");
      showMessage("Something went wrong");
    }
  }

  void clearForm() {
    vehicleController.clear();
    mobileController.clear();
    qrController.clear();
    setState(() {
      images = [null, null, null];
      compressedImages.clear();
      showQrSection = false;
    });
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
      textCapitalization: TextCapitalization.characters,
      maxLength: 10,
      // 2. Intercepts any entry (pasted text, hardware keyboard, etc.) and transforms it to uppercase
      inputFormatters: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          return newValue.copyWith(text: newValue.text.toUpperCase());
        }),
      ],
      style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        prefixIcon: Icon(icon, color: MyColors.primaryColor, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: MyColors.primaryColor, width: 1.5),
        ),
      ),
    );
  }
  ///in use
/*
  Widget buildImageBox(int index) {
    return GestureDetector(
      onTap: () {
        showImagePickerOptions(index);
      },
      child: Container(
        height: 90,
        width: 90,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: images[index] == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              color: MyColors.primaryColor,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              "Add Image",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            )
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.file(
            images[index]!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
*/
  Widget buildImageBox(int index) {

    bool isLocked = false;

    // =========================================
    // SEQUENTIAL VALIDATION
    // =========================================

    if (index == 1 && images[0] == null) {
      isLocked = true;
    }

    if (index == 2 && images[0] == null) {
      isLocked = true;
    }

    return GestureDetector(

      onTap: () {

        // =====================================
        // BLOCK NEXT IMAGE
        // =====================================

        if (isLocked) {

          showMessage(
            "Please upload previous image first",
          );

          return;
        }

        // =====================================
        // PICK IMAGE
        // =====================================

        if (images[index] == null) {

          showImagePickerOptions(index);

        } else {

          // =====================================
          // IMAGE PREVIEW + DELETE
          // =====================================

          showModalBottomSheet(

            context: context,

            backgroundColor: Colors.white,

            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),

            builder: (_) {

              return SafeArea(

                child: Padding(

                  padding: const EdgeInsets.all(16),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        height: 4,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      const SizedBox(height: 20),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          images[index]!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: () {

                            Navigator.pop(context);

                            setState(() {

                              images[index] = null;

                              compressedImages.clear();
                              for (var image in images) {

                                if (image != null) {
                                  compressedImages.add(image);
                                }
                              }
                            });
                          },

                          icon: const Icon(Icons.delete_outline),

                          label: const Text(
                            "Delete Image",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              );
            },
          );
        }
      },

      child: Opacity(

        opacity: isLocked ? 0.5 : 1,
        child: AspectRatio(

          aspectRatio: 1,

          child: Container(

            // width: MediaQuery.of(context).size.width * 0.25,
            // height: MediaQuery.of(context).size.width * 0.25,

            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isLocked
                    ? Colors.grey.shade300
                    : Colors.grey.shade200,
              ),
            ),

            child: images[index] == null

                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Icon(
                  isLocked
                      ? Icons.lock_outline_rounded
                      : Icons.add_a_photo_outlined,
                  color: isLocked
                      ? Colors.grey
                      : MyColors.primaryColor,
                  size: 24,
                ),

                const SizedBox(height: 6),

                Text(

                  isLocked
                      ? "Locked"
                      : "Add Image",

                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            )

                : Stack(

              children: [

                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.file(
                    images[index]!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),

                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    String location = SessionManager().locationName.toString();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light background foundation
      appBar: AppBar(
        elevation: 0,
        backgroundColor: MyColors.primaryColor, // Matching top dark color segment
        centerTitle: true,
        title:  Text(
          "Registration",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: MediaQuery.of(context).size.width < 360 ? 24 : 30,
          ),
        ),
        actions: [

          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
            ),

            onPressed: () async {

              showDialog(

                context: context,

                builder: (_) {

                  return AlertDialog(

                    backgroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),

                    title: const Text(
                      "Logout",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    content: const Text(
                      "Are you sure you want to logout?",
                    ),

                    actions: [

                      TextButton(

                        onPressed: () {

                          Navigator.pop(context);
                        },

                        child: Text(

                          "No",

                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),

                      ElevatedButton(

                        style: ElevatedButton.styleFrom(

                          backgroundColor:
                          MyColors.primaryColor,

                          foregroundColor: Colors.white,

                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                        ),

                        onPressed: () async {

                          Navigator.pop(context);

                          await SessionManager().logout();

                          if (!mounted) return;

                          Navigator.pushAndRemoveUntil(

                            context,

                            MaterialPageRoute(
                              builder: (_) => LoginScreen(),
                            ),

                                (route) => false,
                          );
                        },

                        child: const Text("Yes"),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: MyColors.primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.04,
                  ),

             /*     GridView.builder(

                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,

                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.95,
                    ),

                    itemBuilder: (context, index) {

                      // =====================================
                      // TOTAL COUNT
                      // =====================================

                      if (index == 0) {

                        return buildDashboardCard(

                          title: "Total Regiatration",

                          count: totalCount,

                          icon: Icons.dashboard_rounded,

                          color: const Color(0xFF2563EB),
                        );
                      }

                      // =====================================
                      // CASH
                      // =====================================

                      if (index == 1) {

                        return buildDashboardCard(

                          title: "Cash",

                          count: offlineCount,

                          icon: Icons.currency_rupee_rounded,

                          color: const Color(0xFFF59E0B),
                        );
                      }

                      // =====================================
                      // ONLINE
                      // =====================================

                      if (index == 2) {

                        return buildDashboardCard(

                          title: "Online",

                          count: onlineCount,

                          icon: Icons.cloud_done_rounded,

                          color: const Color(0xFF10B981),
                        );
                      }

                      // =====================================
                      // OFFLINE DATA
                      // =====================================

                      if (index == 3) {

                        return ValueListenableBuilder<int>(

                          valueListenable:
                          SyncManager.pendingCountNotifier,

                          builder: (context, count, _) {

                            return ValueListenableBuilder<bool>(

                              valueListenable:
                              SyncManager.syncingNotifier,

                              builder: (context, syncing, _) {

                                return buildDashboardCard(

                                  title:
                                  syncing
                                      ? "Syncing"
                                      : "Offline",

                                  count: count.toString(),

                                  icon:
                                  syncing
                                      ? Icons.sync_rounded
                                      : Icons.cloud_off_rounded,

                                  color:
                                  count == 0
                                      ? Colors.green
                                      : Colors.orange,
                                );
                              },
                            );
                          },
                        );
                      }

                      // =====================================
                      // TOTAL AMOUNT
                      // =====================================

                      return buildDashboardCard(

                        title: "Amount",

                        count: totalamout,

                        icon: Icons.account_balance_wallet_rounded,

                        color: const Color(0xFF7C3AED),
                      );
                    },
                  ),*/
                /*  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ======================================
                        // EXPANDABLE HEADER
                        // ======================================
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() {
                              isDashboardExpanded = !isDashboardExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: MyColors.primaryColor.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.dashboard_rounded,
                                    color: MyColors.primaryColor,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "Dashboard: $username - $location",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: darkText,
                                    ),
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: isDashboardExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 250),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 24,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ======================================
                        // EXPANDABLE CONTENT (Restructured Layout)
                        // ======================================
                        AnimatedCrossFade(
                          firstChild: const SizedBox(),
                          secondChild: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                            child: Column(
                              children: [
                                // FIRST ROW: Cash, Online, and Amount
                                Row(
                                  children: [
                                    Expanded(
                                      child: buildDashboardCard(
                                        title: "Cash",
                                        count: offlineamt,
                                        icon: Icons.currency_rupee_rounded,
                                        color: const Color(0xFFF59E0B),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: buildDashboardCard(
                                        title: "Online",
                                        count: onlineamt,
                                        icon: Icons.cloud_done_rounded,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: buildDashboardCard(
                                        title: "Amount",
                                        count: totalamout,
                                        icon: Icons.account_balance_wallet_rounded,
                                        color: const Color(0xFF7C3AED),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // SECOND ROW: Offline (Sync Status) and Total (Rectangular Block)
                                Row(
                                  children: [
                                    // Offline/Syncing Box (Takes up 1 part of the width)
                                    Expanded(
                                      flex: 1,
                                      child: ValueListenableBuilder<int>(
                                        valueListenable: SyncManager.pendingCountNotifier,
                                        builder: (context, count, _) {
                                          return ValueListenableBuilder<bool>(
                                            valueListenable: SyncManager.syncingNotifier,
                                            builder: (context, syncing, _) {
                                              return buildDashboardCard(
                                                title: syncing ? "Syncing" : "Offline",
                                                count: count.toString(),
                                                icon: syncing ? Icons.sync_rounded : Icons.cloud_off_rounded,
                                                color: count == 0 ? Colors.green : Colors.orange,
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Total Rectangular Box (Takes up 2 parts of the width to make it a rectangle)
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        height: 76, // Matches standard professional heights of your other custom cards
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.grey.shade100),
                                        ),
                                        child: Row(
                                          children: [
                                            // Left side of Total Box: Icon and Main Label/Count
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets.all(4),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFF2563EB).withOpacity(0.1),
                                                          borderRadius: BorderRadius.circular(6),
                                                        ),
                                                        child: const Icon(
                                                          Icons.dashboard_rounded,
                                                          size: 14,
                                                          color: Color(0xFF2563EB),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        "Total",
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                          color: darkText,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    totalCount,
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: Color(0xFF2563EB),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),

                                            // Right side of Total Box: Bigger Cash and Online breakdowns
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF59E0B).withOpacity(0.08),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Text(
                                                            cashcount,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 13, // Increased font size
                                                              color: Color(0xFFF59E0B),
                                                            ),
                                                          ),
                                                          const Text(
                                                            "Cash",
                                                            style: TextStyle(
                                                              fontSize: 10, // Increased font size
                                                              fontWeight: FontWeight.w600,
                                                              color: Colors.black54,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF10B981).withOpacity(0.08),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Text(
                                                            onlinecount,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 13, // Increased font size
                                                              color: Color(0xFF10B981),
                                                            ),
                                                          ),
                                                          const Text(
                                                            "Online",
                                                            style: TextStyle(
                                                              fontSize: 10, // Increased font size
                                                              fontWeight: FontWeight.w600,
                                                              color: Colors.black54,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          crossFadeState: isDashboardExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                        ),
                      ],
                    ),
                  ),*/
                  // Container(
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(14),
                  //     border: Border.all(color: Colors.grey.shade200, width: 1),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         color: Colors.black.withOpacity(0.03),
                  //         blurRadius: 10,
                  //         offset: const Offset(0, 2),
                  //       ),
                  //     ],
                  //   ),
                  //   child: Column(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       // ======================================
                  //       // EXPANDABLE HEADER
                  //       // ======================================
                  //       InkWell(
                  //         borderRadius: BorderRadius.circular(14),
                  //         onTap: () {
                  //           setState(() {
                  //             isDashboardExpanded = !isDashboardExpanded;
                  //           });
                  //         },
                  //         child: Padding(
                  //           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  //           child: Row(
                  //             children: [
                  //               Container(
                  //                 padding: const EdgeInsets.all(6),
                  //                 decoration: BoxDecoration(
                  //                   color: MyColors.primaryColor.withOpacity(0.08),
                  //                   borderRadius: BorderRadius.circular(10),
                  //                 ),
                  //                 child: Icon(
                  //                   Icons.dashboard_rounded,
                  //                   color: MyColors.primaryColor,
                  //                   size: 18,
                  //                 ),
                  //               ),
                  //               const SizedBox(width: 12),
                  //               Expanded(
                  //                 child: Text(
                  //                   "Dashboard: $username - $location",
                  //                   style: TextStyle(
                  //                     fontSize: 15,
                  //                     fontWeight: FontWeight.w600,
                  //                     color: darkText,
                  //                   ),
                  //                 ),
                  //               ),
                  //               AnimatedRotation(
                  //                 turns: isDashboardExpanded ? 0.5 : 0,
                  //                 duration: const Duration(milliseconds: 250),
                  //                 child: Icon(
                  //                   Icons.keyboard_arrow_down_rounded,
                  //                   size: 24,
                  //                   color: Colors.grey.shade600,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //
                  //       // ======================================
                  //       // EXPANDABLE CONTENT
                  //       // ======================================
                  //       AnimatedCrossFade(
                  //         firstChild: const SizedBox(),
                  //         secondChild: Padding(
                  //           padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  //           child: Column(
                  //             children: [
                  //               // FIRST ROW: Amount, Cash, Online/UPI
                  //               Row(
                  //                 children: [
                  //                   Expanded(
                  //                     child: buildDashboardCard(
                  //                       title: "Total Amount",
                  //                       count: totalamout,
                  //                       icon: Icons.account_balance_wallet_rounded,
                  //                       color: const Color(0xFF7C3AED),
                  //                     ),
                  //                   ),
                  //                   const SizedBox(width: 8),
                  //                   Expanded(
                  //                     child: buildDashboardCard(
                  //                       title: "Cash",
                  //                       count: offlineamt,
                  //                       icon: Icons.currency_rupee_rounded,
                  //                       color: const Color(0xFFF59E0B),
                  //                     ),
                  //                   ),
                  //                   const SizedBox(width: 8),
                  //                   Expanded(
                  //                     child: buildDashboardCard(
                  //                       title: "UPI",
                  //                       count: onlineamt,
                  //                       icon: Icons.cloud_done_rounded,
                  //                       color: const Color(0xFF10B981),
                  //                     ),
                  //                   ),
                  //                 ],
                  //               ),
                  //               const SizedBox(height: 8),
                  //
                  //               // SECOND ROW: Total Block (Perfectly aligned to columns above)
                  //               Container(
                  //                 height: 76,
                  //                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  //                 decoration: BoxDecoration(
                  //                   color: Colors.grey.shade50,
                  //                   borderRadius: BorderRadius.circular(10),
                  //                   border: Border.all(color: Colors.grey.shade100),
                  //                 ),
                  //                 child: Row(
                  //                   children: [
                  //                     // Aligns under "Amount" column
                  //                     Expanded(
                  //                       child: Column(
                  //                         crossAxisAlignment: CrossAxisAlignment.start,
                  //                         mainAxisAlignment: MainAxisAlignment.center,
                  //                         children: [
                  //                           Row(
                  //                             children: [
                  //                               Container(
                  //                                 padding: const EdgeInsets.all(4),
                  //                                 decoration: BoxDecoration(
                  //                                   color: const Color(0xFF2563EB).withOpacity(0.1),
                  //                                   borderRadius: BorderRadius.circular(6),
                  //                                 ),
                  //                                 child: const Icon(
                  //                                   Icons.dashboard_rounded,
                  //                                   size: 14,
                  //                                   color: Color(0xFF2563EB),
                  //                                 ),
                  //                               ),
                  //                               const SizedBox(width: 6),
                  //                               Text(
                  //                                 "Total ",
                  //                                 style: TextStyle(
                  //                                   fontSize: 12,
                  //                                   fontWeight: FontWeight.w600,
                  //                                   color: darkText,
                  //                                 ),
                  //                               ),
                  //                             ],
                  //                           ),
                  //                           const SizedBox(height: 4),
                  //                           Text(
                  //                             totalCount,
                  //                             style: const TextStyle(
                  //                               fontSize: 18,
                  //                               fontWeight: FontWeight.bold,
                  //                               color: Color(0xFF2563EB),
                  //                             ),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                     const SizedBox(width: 8),
                  //
                  //                     // Aligns precisely under "Cash" column
                  //                     Expanded(
                  //                       child: Container(
                  //                         padding: const EdgeInsets.symmetric(vertical: 6),
                  //                         decoration: BoxDecoration(
                  //                           color: const Color(0xFFF59E0B).withOpacity(0.08),
                  //                           borderRadius: BorderRadius.circular(6),
                  //                         ),
                  //                         child: Column(
                  //                           mainAxisAlignment: MainAxisAlignment.center,
                  //                           children: [
                  //                             Text(
                  //                               cashcount,
                  //                               style: const TextStyle(
                  //                                 fontWeight: FontWeight.bold,
                  //                                 fontSize: 13,
                  //                                 color: Color(0xFFF59E0B),
                  //                               ),
                  //                             ),
                  //                             const Text(
                  //                               "Cash",
                  //                               style: TextStyle(
                  //                                 fontSize: 10,
                  //                                 fontWeight: FontWeight.w600,
                  //                                 color: Colors.black54,
                  //                               ),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                       ),
                  //                     ),
                  //                     const SizedBox(width: 8),
                  //
                  //                     // Aligns precisely under "Online" column
                  //                     Expanded(
                  //                       child: Container(
                  //                         padding: const EdgeInsets.symmetric(vertical: 6),
                  //                         decoration: BoxDecoration(
                  //                           color: const Color(0xFF10B981).withOpacity(0.08),
                  //                           borderRadius: BorderRadius.circular(6),
                  //                         ),
                  //                         child: Column(
                  //                           mainAxisAlignment: MainAxisAlignment.center,
                  //                           children: [
                  //                             Text(
                  //                               onlinecount,
                  //                               style: const TextStyle(
                  //                                 fontWeight: FontWeight.bold,
                  //                                 fontSize: 13,
                  //                                 color: Color(0xFF10B981),
                  //                               ),
                  //                             ),
                  //                             const Text(
                  //                               "Online",
                  //                               style: TextStyle(
                  //                                 fontSize: 10,
                  //                                 fontWeight: FontWeight.w600,
                  //                                 color: Colors.black54,
                  //                               ),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //
                  //               // THIRD ROW: Conditional Sync/Offline Status (Shows only if count >= 1)
                  //               ValueListenableBuilder<int>(
                  //                 valueListenable: SyncManager.pendingCountNotifier,
                  //                 builder: (context, count, _) {
                  //                   if (count < 1) return const SizedBox.shrink(); // Hides completely when 0
                  //
                  //                   return Padding(
                  //                     padding: const EdgeInsets.only(top: 8.0),
                  //                     child: ValueListenableBuilder<bool>(
                  //                       valueListenable: SyncManager.syncingNotifier,
                  //                       builder: (context, syncing, _) {
                  //                         return SizedBox(
                  //                           width: double.infinity, // Spans clean horizontally
                  //                           child: buildDashboardCard(
                  //                             title: syncing ? "Syncing" : "Offline",
                  //                             count: count.toString(),
                  //                             icon: syncing ? Icons.sync_rounded : Icons.cloud_off_rounded,
                  //                             color: Colors.orange,
                  //                           ),
                  //                         );
                  //                       },
                  //                     ),
                  //                   );
                  //                 },
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //         crossFadeState: isDashboardExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  //         duration: const Duration(milliseconds: 250),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ======================================
                        // EXPANDABLE HEADER
                        // ======================================
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() {
                              isDashboardExpanded = !isDashboardExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: MyColors.primaryColor.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.dashboard_rounded,
                                    color: MyColors.primaryColor,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "Dashboard: $username - $location",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: darkText,
                                    ),
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: isDashboardExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 250),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 24,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ======================================
                        // EXPANDABLE CONTENT (Tabular Form Layout)
                        // ======================================
                        AnimatedCrossFade(
                          firstChild: const SizedBox(),
                          secondChild: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                            child: Column(
                              children: [
                                // FIRST ROW: Total (Count), Cash (Count), UPI (Count)
                                Row(
                                  children: [
                                    // Column 1: Total Count (Blue theme)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                // Container(
                                                //   padding: const EdgeInsets.all(4),
                                                //   decoration: BoxDecoration(
                                                //     color: const Color(0xFF2563EB).withOpacity(0.1),
                                                //     borderRadius: BorderRadius.circular(6),
                                                //   ),
                                                //   child: const Icon(Icons.dashboard_rounded, size: 14, color: Color(0xFF2563EB)),
                                                //),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "Total Count",
                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: darkText),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              totalCount,
                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Column 2: Cash Count (Orange theme)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF59E0B).withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              "Cash",
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
                                            ),
                                            Text(
                                              cashcount,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFF59E0B)),
                                            ),
                                            const SizedBox(height: 2),

                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Column 3: UPI/Online Count (Green theme)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981).withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              "Online",
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
                                            ),
                                            Text(
                                              onlinecount,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF10B981)),
                                            ),
                                            const SizedBox(height: 2),

                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // SECOND ROW: Total Amount, Cash Amount, UPI Amount (Matching Styles and Borders)
                                Row(
                                  children: [
                                    // Column 1: Total Amount (Blue Theme Background & Grey Border)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2563EB).withOpacity(0.05), // Blue tint matching row 1
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)), // Grey border added
                                        ),
                                        child: Column(
                                          //crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //const Icon(Icons.account_balance_wallet_rounded, size: 14, color: Color(0xFF2563EB)),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "Total Amount",
                                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: darkText),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              totalamout,
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Column 2: Cash Amount (Orange Theme Background & Grey Border)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF59E0B).withOpacity(0.08), // Orange tint matching row 1
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)), // Grey border added
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              "Cash Amt",
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
                                            ),
                                            Text(
                                              offlineamt,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFF59E0B)),
                                            ),
                                            const SizedBox(height: 2),

                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Column 3: UPI Amount (Green Theme Background & Grey Border)
                                    Expanded(
                                      child: Container(
                                        height: 76,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981).withOpacity(0.08), // Green tint matching row 1
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFE2E8F0)), // Grey border added
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              "UPI Amt",
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
                                            ),
                                            Text(
                                              onlineamt,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF10B981)),
                                            ),
                                            const SizedBox(height: 2),

                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // THIRD ROW: Conditional Sync/Offline Status (Shows only if count >= 1)
                                ValueListenableBuilder<int>(
                                  valueListenable: SyncManager.pendingCountNotifier,
                                  builder: (context, count, _) {
                                    if (count < 1) return const SizedBox.shrink();

                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: ValueListenableBuilder<bool>(
                                        valueListenable: SyncManager.syncingNotifier,
                                        builder: (context, syncing, _) {
                                          return SizedBox(
                                            width: double.infinity,
                                            child: buildDashboardCard(
                                              title: syncing ? "Syncing" : "Offline",
                                              count: count.toString(),
                                              icon: syncing ? Icons.sync_rounded : Icons.cloud_off_rounded,
                                              color: Colors.orange,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          crossFadeState: isDashboardExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Floating Interactive Content Dashboard Card
                  Card(
                    color: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width < 360 ? 16 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Vehicle Details",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: darkText,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          buildTextField(
                            hint: "Vehicle Registration Number",
                            icon: Icons.directions_car_outlined,
                            controller: vehicleController,

                          ),
                          const SizedBox(height: 16),
                          buildTextField(
                            hint: "Mobile Number",
                            icon: Icons.phone_outlined,
                            controller: mobileController,
                            keyboardType: TextInputType.phone,

                          ),

                          // Dynamic QR segment integration logic
                          if (showQrSection) ...[
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.qr_code_scanner_rounded, color: MyColors.primaryColor, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        "QR Verification",
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: darkText),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: MyColors.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: openQrScanner,
                                      icon: const Icon(Icons.qr_code_scanner, size: 18),
                                      label: const Text("Scan QR Code", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  buildTextField(
                                    hint: "Scanned QR Number",
                                    icon: Icons.qr_code_rounded,
                                    controller: qrController,
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),
                          Text(
                            "Upload Documentation",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: darkText),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Minimum of 2 photographs are required to proceed",
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [

                              Expanded(
                                child: buildImageBox(0),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: buildImageBox(1),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: buildImageBox(2),
                              ),
                            ],
                          ),

                          // Dynamic payment / submission pipeline triggers
                          if (uploadedImagesCount >= 2) ...[
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: MyColors.primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: confirmRegistration,
                                child: const Text(
                                  "Proceed To Payment",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget buildDashboardCard({

    required String title,
    required String count,
    required IconData icon,
    required Color color,

  }) {

    return Container(

      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(15),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [

              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TweenAnimationBuilder<double>(

                  tween: Tween(
                    begin: 0,
                    end:
                    icon == Icons.sync_rounded
                        ? 1
                        : 0,
                  ),

                  duration: const Duration(seconds: 1),

                  builder: (context, value, child) {

                    return Transform.rotate(

                      angle:
                      icon == Icons.sync_rounded
                          ? value * 6.3
                          : 0,

                      child: child,
                    );
                  },

                  child: Icon(
                    icon,
                    size: 18,
                    color: color,
                  ),
                ),
              ),
            ],
          ),

          Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadDashboardData() async {

    try {

       username = await SessionManager().getUsername();

      final result =
      await dashboardService.getDashboardDetails(
        username: username ?? '',
      );

      if (result.isNotEmpty) {

        final data = result.first;
        //print("data $data");

        setState(() {

          cashcount = data.cascnt;
          onlinecount = data.onlinecnt;
          totalCount = data.TotalCnt;
          offlineamt = data.CashAmt;
          onlineamt = data.onlineamt;
          totalamout = data.totalamt;

        });
      }

    } catch (e) {

      print(
        "DASHBOARD ERROR : $e",
      );
    }
  }
}
