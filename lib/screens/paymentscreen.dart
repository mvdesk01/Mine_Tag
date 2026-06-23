
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mine_tags/databse/repository/registration_service_repository.dart';
import 'package:mine_tags/model/registration_model.dart';
import 'package:mine_tags/service/MyColors.dart';
import 'package:mine_tags/service/session_manager.dart';

class PaymentScreen extends StatefulWidget {

  final String vehicleNo;
  final String mobileNo;
  final String tagSerialNo;

  final String documentID1;
  final String documentID2;
  final String? documentID3;

  final double latitude;
  final double longitude;

  const PaymentScreen({

    super.key,

    required this.vehicleNo,
    required this.mobileNo,
    required this.tagSerialNo,

    required this.documentID1,
    required this.documentID2,
    this.documentID3,

    required this.latitude,
    required this.longitude,
  });

  @override
  State<PaymentScreen> createState() =>
      _PaymentscreenState();
}

/*
class _PaymentscreenState extends State<PaymentScreen> {

  final VehicleRegistrationRepository
  _repository =
  VehicleRegistrationRepository();

  String selectedMethod = "";

  bool isLoading = false;

  void showSuccessDialog(String message) {

    showDialog(

      context: context,

      builder: (_) {

        return AlertDialog(

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),

          title: const Row(
            children: [

              Icon(
                Icons.check_circle,
                color: Colors.green,
              ),

              SizedBox(width: 10),

              Text("Success"),
            ],
          ),

          content: Text(
            message,

            style: const TextStyle(
              fontSize: 16,
            ),
          ),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.pop(context);

                Navigator.pop(context, true);

              },

              child: const Text(
                "OK",

                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Future<void> submitRegistration() async {

    String locationid = SessionManager().locationId.toString();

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

      // ====================================
      // GET USERNAME FROM SESSION
      // ====================================

      String? username =
      await SessionManager().getUsername();

      // ====================================
      // TRANSACTION ID
      // ====================================

      String transactionId =
      selectedMethod == "Cash"
          ? "CASH"
          : "ONLINE_TXN_ID";

      // ====================================
      // CREATE MODEL
      // ====================================

      VehicleRegistrationModel model =

      VehicleRegistrationModel(

        regID: "0",

        locationID: locationid,

        vehicleNo: widget.vehicleNo,

        mobileNo: widget.mobileNo,

        tagSerialNo: "E2VSDF0123456856230",

        documentID1: widget.documentID1,

        documentID2: widget.documentID2,

        documentID3:
        widget.documentID3 ?? "",

        requestMode:
        "ONLINE",

        transactionAmt: "130",

        transactionID: transactionId,

        transactionDate:
        DateFormat(
          'dd/MM/yyyy',
        ).format(
          DateTime.now(),
        ),

        latitude:
        widget.latitude.toString(),

        longitude:
        widget.longitude.toString(),

        // ==================================
        // P = PENDING
        // Y = SYNCED
        // ==================================

        status: "Y",
          syncStatus: "P",


        entryBy: username ?? "",
        flag: "I"


      );

      // ====================================
      // CALL REPOSITORY
      // ====================================

      String response =

      await _repository.registerVehicle(
        model: model,
      );

      // ====================================
      // SUCCESS
      // ====================================

      if (response.toLowerCase().contains(
          "registration")) {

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
          msg: "Registration Failed",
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

  Widget paymentCard({

    required String title,
    required String subtitle,
    required IconData icon,

  }) {

    bool isSelected =
        selectedMethod == title;

    return GestureDetector(

      onTap: () {

        setState(() {
          selectedMethod = title;
        });
      },

      child: AnimatedContainer(

        duration:
        const Duration(milliseconds: 250),

        margin:
        const EdgeInsets.only(bottom: 18),

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(

          color: isSelected
              ? Colors.blue.shade50
              : Colors.white,

          borderRadius:
          BorderRadius.circular(22),

          border: Border.all(

            color: isSelected
                ? Colors.blue
                : Colors.grey.shade300,

            width: 1.5,
          ),

          boxShadow: [

            BoxShadow(

              color:
              Colors.black.withOpacity(0.04),

              blurRadius: 10,

              offset: const Offset(0, 4),
            )
          ],
        ),

        child: Row(

          children: [

            Container(

              height: 58,
              width: 58,

              decoration: BoxDecoration(

                color: isSelected
                    ? Colors.blue
                    : Colors.grey.shade100,

                borderRadius:
                BorderRadius.circular(16),
              ),

              child: Icon(

                icon,

                color: isSelected
                    ? Colors.white
                    : Colors.black87,

                size: 28,
              ),
            ),

            const SizedBox(width: 18),

            Expanded(

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(

                    title,

                    style: const TextStyle(

                      fontSize: 18,

                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(

                    subtitle,

                    style: TextStyle(

                      color:
                      Colors.grey.shade700,

                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            if (isSelected)

              const Icon(
                Icons.check_circle,
                color: Colors.blue,
              ),
          ],
        ),
      ),
    );
  }

  Widget paymentInfoBox() {

    if (selectedMethod.isEmpty) {

      return const SizedBox();
    }

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(

        color: Colors.grey.shade100,

        borderRadius:
        BorderRadius.circular(22),
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          const Text(

            "Payment Details",

            style: TextStyle(

              fontSize: 18,

              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          if (selectedMethod == "Cash")

            const Text(

              "Amount needs to be deposited at counter.\n\nAmount: ₹130",

              style: TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),

          if (selectedMethod == "Online")

            const Text(

              "Online payment amount is ₹130.\n\nPayment gateway integration will be added later.",

              style: TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      Colors.grey.shade50,

      appBar: AppBar(

        elevation: 0,

        backgroundColor: Colors.white,

        centerTitle: true,

        iconTheme:
        const IconThemeData(
          color: Colors.black,
        ),

        title: const Text(

          "Payment",

          style: TextStyle(

            color: Colors.black,

            fontWeight:
            FontWeight.w700,
          ),
        ),
      ),

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.all(22),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              const Text(

                "Choose Payment Method",

                style: TextStyle(

                  fontSize: 28,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(

                "Select your preferred payment option",

                style: TextStyle(

                  color: Colors.grey.shade700,

                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 30),

              paymentCard(

                title: "Cash",

                subtitle:
                "Pay directly at registration counter",

                icon:
                Icons.payments_outlined,
              ),

              paymentCard(

                title: "Online",

                subtitle:
                "Pay securely using online gateway",

                icon:
                Icons.account_balance_wallet_outlined,
              ),

              const SizedBox(height: 10),

              paymentInfoBox(),

              const Spacer(),

              SizedBox(

                width: double.infinity,

                height: 58,

                child: ElevatedButton(

                  style:
                  ElevatedButton.styleFrom(

                    backgroundColor:
                    Colors.black,

                    shape:
                    RoundedRectangleBorder(

                      borderRadius:
                      BorderRadius.circular(18),
                    ),
                  ),

                  onPressed:
                  isLoading
                      ? null
                      : submitRegistration,

                  child: isLoading

                      ? const SizedBox(

                    height: 24,
                    width: 24,

                    child:
                    CircularProgressIndicator(

                      color: Colors.white,

                      strokeWidth: 2,
                    ),
                  )

                      : const Text(

                    "Submit",

                    style: TextStyle(

                      fontSize: 18,

                      color: Colors.white,

                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
*/
///new
class _PaymentscreenState extends State<PaymentScreen> {

  final VehicleRegistrationRepository
  _repository =
  VehicleRegistrationRepository();

  bool isLoading = false;
  String selectedMethod = "Cash"; // Default selection: 'Cash' or 'Online'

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
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, true);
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

  Future<void> submitRegistration() async {
    String locationid = SessionManager().locationId.toString();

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
          vehicleNo: widget.vehicleNo,
          engineno: "",
          chassisno: "",
          mobileNo: widget.mobileNo,
          tagSerialNo: widget.tagSerialNo,
          documentID1: widget.documentID1,
          documentID2: widget.documentID2,
          documentID3: widget.documentID3 ?? "",
          requestMode: "ONLINE",
          transactionAmt: "130",
          transactionID: transactionId,
          transactionDate: DateFormat('dd/MM/yyyy').format(DateTime.now()),
          latitude: widget.latitude.toString(),
          longitude: widget.longitude.toString(),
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
          msg: "Registration Faileddd",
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

  Widget paymentCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    bool isSelected = selectedMethod == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? MyColors.primaryColor.withOpacity(0.06)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? MyColors.primaryColor
                : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? MyColors.primaryColor
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: isSelected ? null : Border.all(color: Colors.grey.shade200),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : Colors.grey.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? MyColors.primaryColor : Colors.grey.shade300,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget paymentInfoBox() {
    if (selectedMethod.isEmpty) {
      return const SizedBox();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: MyColors.primaryColor),
              const SizedBox(width: 8),
              const Text(
                "Payment Details",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            selectedMethod == "Cash"
                ? "Amount needs to be deposited at counter.\n\nTotal Payable: ₹130"
                : "Online payment amount is ₹130.\n\nPayment gateway integration will be added later.",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: MyColors.primaryColor,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Payment",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Stack(
        children: [
          // ==========================================
          // TOP BACKGROUND BRAND LAYER
          // ==========================================
          Container(
            height: 140,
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
          // PERSISTENT FLOATING TRANSACTION CARD
          // ==========================================
          // SafeArea(
          //   child: LayoutBuilder(
          //     builder: (context, constraints) {
          //       return SingleChildScrollView(
          //         physics: const ClampingScrollPhysics(),
          //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          //         child: ConstrainedBox(
          //           constraints: BoxConstraints(
          //             minHeight: constraints.maxHeight - 20,
          //           ),
          //           child: IntrinsicHeight(
          //             child: Column(
          //               crossAxisAlignment: CrossAxisAlignment.stretch,
          //               children: [
          //                 const SizedBox(height: 10),
          //                 Card(
          //                   color: Colors.white,
          //                   elevation: 4,
          //                   shadowColor: Colors.black.withOpacity(0.12),
          //                   shape: RoundedRectangleBorder(
          //                     borderRadius: BorderRadius.circular(24),
          //                   ),
          //                   child: Padding(
          //                     padding: const EdgeInsets.all(24.0),
          //                     child: Column(
          //                       crossAxisAlignment: CrossAxisAlignment.start,
          //                       children: [
          //                         const Text(
          //                           "Choose Method",
          //                           style: TextStyle(
          //                             fontSize: 16,
          //                             fontWeight: FontWeight.w700,
          //                             color: Color(0xFF1E293B),
          //                             letterSpacing: 0.2,
          //                           ),
          //                         ),
          //                         const SizedBox(height: 4),
          //                         Text(
          //                           "Select your preferred settlement layout channel",
          //                           style: TextStyle(
          //                             color: Colors.grey.shade500,
          //                             fontSize: 13,
          //                           ),
          //                         ),
          //                         const SizedBox(height: 24),
          //
          //
          //                         paymentCard(
          //                           title: "Cash",
          //                           subtitle: "Pay directly at registration counter",
          //                           icon: Icons.payments_outlined,
          //                         ),
          //
          //                         paymentCard(
          //                           title: "Online",
          //                           subtitle: "Pay securely using online gateway",
          //                           icon: Icons.account_balance_wallet_outlined,
          //                         ),
          //
          //                         const SizedBox(height: 8),
          //                         paymentInfoBox(),
          //                       ],
          //                     ),
          //                   ),
          //                 ),
          //                 const Spacer(),
          //                 const SizedBox(height: 24),
          //
          //                 // Final submission pipeline invocation button
          //                 SizedBox(
          //                   width: double.infinity,
          //                   height: 52,
          //                   child: ElevatedButton(
          //                     style: ElevatedButton.styleFrom(
          //                       elevation: 0,
          //                       backgroundColor: MyColors.primaryColor,
          //                       foregroundColor: Colors.white,
          //                       shape: RoundedRectangleBorder(
          //                         borderRadius: BorderRadius.circular(14),
          //                       ),
          //                     ),
          //                     onPressed: isLoading ? null : submitRegistration,
          //                     child: isLoading
          //                         ? const SizedBox(
          //                       height: 22,
          //                       width: 22,
          //                       child: CircularProgressIndicator(
          //                         color: Colors.white,
          //                         strokeWidth: 2.5,
          //                       ),
          //                     )
          //                         : const Text(
          //                       "Submit Registration",
          //                       style: TextStyle(
          //                         fontSize: 16,
          //                         fontWeight: FontWeight.w700,
          //                       ),
          //                     ),
          //                   ),
          //                 ),
          //                 const SizedBox(height: 14),
          //               ],
          //             ),
          //           ),
          //         ),
          //       );
          //     },
          //   ),
          // ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 20,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFFE2E8F0),
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Choose Method",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Select your preferred settlement layout channel",
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // SIDE BY SIDE SQUARE BOXES WITH SUBTITLES
                                  Row(
                                    children: [
                                      // CASH CARD
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedMethod = "Cash";
                                            });
                                          },
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            height: 135, // Slightly increased height to accommodate subtitles nicely
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                            decoration: BoxDecoration(
                                              color: selectedMethod == "Cash"
                                                  ? MyColors.primaryColor.withOpacity(0.05)
                                                  : Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: selectedMethod == "Cash"
                                                    ? MyColors.primaryColor
                                                    : const Color(0xFFE2E8F0), // Fixed color instance
                                                width: selectedMethod == "Cash" ? 1.8 : 1,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.payments_outlined,
                                                  color: selectedMethod == "Cash"
                                                      ? MyColors.primaryColor
                                                      : Colors.grey.shade600,
                                                  size: 26,
                                                ),
                                                const SizedBox(height: 8),
                                                const Text(
                                                  "Cash",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Pay directly at registration counter",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // ONLINE CARD
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedMethod = "Online";
                                            });
                                          },
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            height: 135, // Balanced matching height
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                            decoration: BoxDecoration(
                                              color: selectedMethod == "Online"
                                                  ? MyColors.primaryColor.withOpacity(0.05)
                                                  : Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: selectedMethod == "Online"
                                                    ? MyColors.primaryColor
                                                    : const Color(0xFFE2E8F0), // Fixed color instance
                                                width: selectedMethod == "Online" ? 1.8 : 1,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.account_balance_wallet_outlined,
                                                  color: selectedMethod == "Online"
                                                      ? MyColors.primaryColor
                                                      : Colors.grey.shade600,
                                                  size: 26,
                                                ),
                                                const SizedBox(height: 8),
                                                const Text(
                                                  "Online / UPI",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Pay securely using online gateway",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),
                                  paymentInfoBox(),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),

                          // DYNAMIC SUBMISSION BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: MyColors.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isLoading ? null : submitRegistration,
                              child: isLoading
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                                  : Text(
                                selectedMethod == "Cash"
                                    ? "Submit Registration"
                                    : "Continue for Payment",
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
