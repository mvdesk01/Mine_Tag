
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mine_tags/databse/repository/registration_service_repository.dart';
import 'package:mine_tags/model/dashboard_service.dart';
import 'package:mine_tags/model/registration_model.dart';
import 'package:mine_tags/screens/loginscreen.dart';
import 'package:mine_tags/screens/paymentscreen.dart';
import 'package:mine_tags/screens/qrscanner.dart';
import 'package:mine_tags/service/MyColors.dart';
import 'package:mine_tags/service/internet_service.dart';
import 'package:mine_tags/service/session_manager.dart';
import 'package:mine_tags/service/sync_manager.dart';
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
  bool isDashboardExpanded = false;
  String? username="";
  bool showPaymentSection = false;
  bool hasInternet = false;
  //String selectedMethod = "";
  String selectedMethod = "Cash";
  final VehicleRegistrationRepository _repository = VehicleRegistrationRepository();
  bool isLoading = false;
  bool isFetchingLocation = false;
  String documentID1="";
  String documentID2="" ;
  String? documentID3;

bool _isFormatting = false;
  @override
  void initState() {
    super.initState();

    SyncManager.refreshPendingCount();
   // qrController.addListener(_formatSerialNumber);


    vehicleController.text = "UK";
    mobileController.text = "9988776655";

    vehicleController.addListener(() {

      if (!vehicleController.text.startsWith("UK")) {

        String value = vehicleController.text
            .replaceAll("UK", "")
            .replaceAll("uk", "");

        vehicleController.value = TextEditingValue(
          text: "UK$value",
          selection: TextSelection.collapsed(
            offset: ("UK$value").length,
          ),
        );
      }
    });


    getCurrentLocation();
    checkInternetForPayment();
    loadDashboardData();

    dashboardListener = () {

      loadDashboardData();
    };

    SyncManager.dashboardRefreshNotifier
        .addListener(
      dashboardListener,
    );
  }

///according to internet
  Future<void> checkInternetForPayment() async {

    bool internet =
    await InternetService()
        .hasInternetAccess();

    setState(() {

      hasInternet = internet;

      selectedMethod =
      internet
          ? "Online"
          : "Cash";

      showPaymentSection =
          uploadedImagesCount >= 2;
    });
  }

  // Future<void> checkInternetForPayment() async {
  //   setState(() {
  //     showPaymentSection = uploadedImagesCount >= 2;
  //   });
  // }
  // void checkValidation() {
  //   String vehicalnumber = vehicleController.text.trim();
  //   String mobilenumber = mobileController.text.trim();
  //   bool isMatched =
  //       vehicleController.text.trim() == vehicalnumber &&
  //           mobileController.text.trim() == mobilenumber;
  //
  //   setState(() {
  //     showQrSection = isMatched;
  //   });
  // }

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
              // ListTile(
              //   leading: Icon(Icons.photo_size_select_actual_rounded, color: MyColors.primaryColor),
              //   title: const Text("Upload Photo", style: TextStyle(fontWeight: FontWeight.w500)),
              //   onTap: () {
              //     Navigator.pop(context);
              //     pickImage(ImageSource.gallery, index);
              //   },
              // ),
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
    String imageHex =
    await convertImageToHex(finalImage);
    // setState(() {
    //   images[index] = finalImage;
    //   if (!compressedImages.contains(finalImage)) {
    //     compressedImages.add(finalImage);
    //   }
    // });
    setState(() {

      images[index] = finalImage;

      if (!compressedImages.contains(finalImage)) {
        compressedImages.add(finalImage);
      }

      // STORE HEX IMMEDIATELY

      if (index == 0) {
        documentID1 = imageHex;
      }

      if (index == 1) {
        documentID2 = imageHex;
      }

      if (index == 2) {
        documentID3 = imageHex;
      }

      showPaymentSection =
          uploadedImagesCount >= 2;
    });
    if (uploadedImagesCount >= 2) {
      setState(() {
        images[index] = finalImage;

        if (!compressedImages.contains(finalImage)) {
          compressedImages.add(finalImage);
        }

        showPaymentSection =
            uploadedImagesCount >= 2;
      });
      //await checkInternetForPayment();
    }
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
       documentID1 = await convertImageToHex(images[0]!);
       documentID2 = await convertImageToHex(images[1]!);
       documentID3;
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

    vehicleController.text = "UK";
    qrController.text = "";

    mobileController.clear();


    documentID1 = "";
    documentID2 = "";
    documentID3 = null;

    setState(() {
      images = [null, null, null];
      compressedImages.clear();
      showQrSection = false;
      showQrSection = false;
    });
  }

  Widget buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
   //readonly,
    TextInputType keyboardType = TextInputType.text,
    maxlength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.characters,
      maxLength: maxlength,
      //readOnly: readonly,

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
                          const SizedBox(height: 10),
                          buildTextField(
                            hint: "Vehicle Registration Number",
                            icon: Icons.directions_car_outlined,
                            controller: vehicleController,
                            maxlength: 10

                          ),
                          const SizedBox(height: 10),
                          buildTextField(
                            hint: "Mobile Number",
                            icon: Icons.phone_outlined,
                            controller: mobileController,
                            maxlength: 10,
                            keyboardType: TextInputType.phone,
                            //
                            // readonly: false
                          ),
                          const SizedBox(height: 10),
                          buildTextField(
                            hint: "Serial Number",
                            icon: Icons.document_scanner,
                            controller: qrController,
                            maxlength: 6,
                            keyboardType: TextInputType.phone,
                          ),

                          const SizedBox(height: 10),
                          buildTextField(
                            hint: "Engine Number",
                            icon: Icons.document_scanner,
                            controller: qrController,
                            maxlength: 6,

                          ),

                          const SizedBox(height: 10),
                          buildTextField(
                            hint: "Chassis Number",
                            icon: Icons.document_scanner,
                            controller: qrController,
                            maxlength: 6,

                          ),

                          // Dynamic QR segment integration logic
                          // if (showQrSection) ...[
                          //   const SizedBox(height: 24),
                          //   Container(
                          //     padding: const EdgeInsets.all(16),
                          //     decoration: BoxDecoration(
                          //       color: const Color(0xFFF8FAFC),
                          //       borderRadius: BorderRadius.circular(16),
                          //       border: Border.all(color: Colors.grey.shade200),
                          //     ),
                          //     child: Column(
                          //       crossAxisAlignment: CrossAxisAlignment.start,
                          //       children: [
                          //         Row(
                          //           children: [
                          //             Icon(Icons.qr_code_scanner_rounded, color: MyColors.primaryColor, size: 20),
                          //             const SizedBox(width: 8),
                          //             Text(
                          //               "QR Verification",
                          //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: darkText),
                          //             ),
                          //           ],
                          //         ),
                          //         const SizedBox(height: 16),
                          //         SizedBox(
                          //           width: double.infinity,
                          //           height: 46,
                          //           child: ElevatedButton.icon(
                          //             style: ElevatedButton.styleFrom(
                          //               elevation: 0,
                          //               backgroundColor: MyColors.primaryColor,
                          //               foregroundColor: Colors.white,
                          //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          //             ),
                          //             onPressed: openQrScanner,
                          //             icon: const Icon(Icons.qr_code_scanner, size: 18),
                          //             label: const Text("Scan QR Code", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          //           ),
                          //         ),
                          //         const SizedBox(height: 14),
                          //         buildTextField(
                          //           hint: "Scanned QR Number",
                          //           icon: Icons.qr_code_rounded,
                          //           controller: qrController,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ],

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
                          if (showPaymentSection) ...[
                            // Text(
                            //   selectedMethod == "Cash"
                            //       ? "Cash Collected ₹129.46"
                            //       : "Online Pay ₹129.46",
                            //   style: const TextStyle(
                            //     fontWeight: FontWeight.bold,
                            //     fontSize: 18,
                            //   ),
                            // ),
                            // const SizedBox(height: 24),

                            buildPaymentSection(),
                          ]
                          // Dynamic payment / submission pipeline triggers
                          // if (uploadedImagesCount >= 2) ...[
                          //   const SizedBox(height: 32),
                          //   SizedBox(
                          //     width: double.infinity,
                          //     height: 52,
                          //     child: ElevatedButton(
                          //       style: ElevatedButton.styleFrom(
                          //         elevation: 0,
                          //         backgroundColor: MyColors.primaryColor,
                          //         foregroundColor: Colors.white,
                          //         shape: RoundedRectangleBorder(
                          //           borderRadius: BorderRadius.circular(12),
                          //         ),
                          //       ),
                          //       onPressed: confirmRegistration,
                          //       child: const Text(
                          //         "Proceed To Payment",
                          //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          //       ),
                          //     ),
                          //   ),
                          // ],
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

  Widget buildPaymentSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Padding(

        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Container(
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: hasInternet
                    ? const Color(0xFF10B981).withOpacity(0.08)
                    : const Color(0xFFF59E0B).withOpacity(0.08),

                borderRadius: BorderRadius.circular(12),
              ),

              child: Row(

                children: [

                  Icon(
                    hasInternet
                        ? Icons.wifi_rounded
                        : Icons.wifi_off_rounded,
                    color: hasInternet
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          hasInternet
                              ? "Internet Available"
                              : "Offline Mode",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          hasInternet
                              ? "Pay ₹129.46"
                              : "Pay ₹129.46 at Counter",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            paymentInfoBox(),

            const SizedBox(height: 20),

            SizedBox(

              width: double.infinity,
              height: 52,

              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                onPressed:  (isLoading || isFetchingLocation)
                    ? null
                    : _validation,

                child: (isLoading || isFetchingLocation)
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )

                    : Text(
                  selectedMethod == "Cash"
                      ? "Submit Registration"
                      : "Continue For Payment",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  ///according to internet
  Widget paymentInfoBox() {

    return Container(

      padding: const EdgeInsets.all(16),

      child: Text(

        selectedMethod == "Cash"

            ? "No internet available. Registration will be saved offline."

            : "Internet available. Online payment can be processed.",
      ),
    );
  }

  Future<void> submitRegistration() async {
    String locationid = SessionManager().locationId.toString();
    // if (images[0] != null) {
    //   documentID1 = await convertImageToHex(images[0]!);
    // }
    //
    // if (images[1] != null) {
    //   documentID2 = await convertImageToHex(images[1]!);
    // }
    //
    // if (images[2] != null) {
    //   documentID3 = await convertImageToHex(images[2]!);
    // }
    String formattedSerialNo =
    formatSerialNumber(qrController.text);

    print(
      "FORMATTED SERIAL NO : $formattedSerialNo",
    );

    if (selectedMethod.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select payment method",
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      String? username = await SessionManager().getUsername();

      String transactionId =
      selectedMethod == "Cash"
          ? "CASH"
          : "ONLINE_TXN_ID";

      VehicleRegistrationModel model = VehicleRegistrationModel(
          regID: "0",
          locationID: locationid,
          vehicleNo: vehicleController.text.trim(),
          engineno: "ds",
          chaisisno: "gdh",
          mobileNo: mobileController.text.trim(),
          tagSerialNo: formattedSerialNo,
          documentID1:  documentID1,
          documentID2:  documentID2,
          documentID3: documentID3 ?? "",
          requestMode: "ONLINE",
          transactionAmt: "129.46",
          transactionID: transactionId,
          transactionDate: DateFormat('dd/MM/yyyy').format(DateTime.now()),
          latitude: latitude.toString(),
          longitude: longitude.toString(),
          status: "P",
          syncStatus: "P",
          entryBy: username ?? "",
          flag: "I"
      );

      String response = await _repository.registerVehicle(
        model: model,
      );

      if (response.toLowerCase().contains("registration")) {
        showSuccessDialog(
          "Registration Completed Successfully",
        );
      } else if (response == "OFFLINE") {
        showSuccessDialog(
          "Registration Saved Offline Successfully.\n\n"
              "You will receive confirmation once "
              "internet connectivity is available.",
        );
      } else {
        Fluttertoast.showToast(
          msg: response,
        );
      }

    } catch (e) {
      print("PAYMENT ERROR : $e");
      Fluttertoast.showToast(
        msg: e.toString(),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }


  String formatSerialNumber(String value) {

    value = value.trim();

    if (value.startsWith("MT")) {
      return value;
    }

    return "MT${value.padLeft(6, '0')}";
  }

  void showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Colors.greenAccent,
                size: 26,
              ),
              const SizedBox(width: 12),
              Text(
                "Success",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              // onPressed: () {
              //   Navigator.pop(context);
              //   Navigator.pop(context, true);
              // },
              onPressed: () async {

                Navigator.pop(context);

                clearForm();

                await loadDashboardData();

                setState(() {
                  showPaymentSection = false;
                  selectedMethod = "Cash";
                });
              },
              child: Text(
                "OK",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: MyColors.primaryColor,
                  fontSize: 15,
                ),
              ),
            )
          ],
        );
      },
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

   _validation() async {
    if (!vehicleController.text.startsWith("UK")) {
      showMessage("Vehicle number must start with UK");
      return ;
    }
    else if(vehicleController.text.trim().length<10){
      showMessage("Enter correct Vehicle Number");
      return ;
    }
    else if(mobileController.text.trim().isEmpty){
      showMessage("Enter mobile number");
      return ;
    }
    else if(qrController.text.isEmpty){
      showMessage("Enter Serial Number");
      return ;
    }
    else if (latitude == null || longitude == null) {

      await getCurrentLocation();

      if (latitude == null || longitude == null) {

        showMessage(
          "Unable to fetch location. Please enable GPS and try again.",
        );

        return;
      }
    }    else{
      submitRegistration();
    }
}
}
