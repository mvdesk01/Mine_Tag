import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mine_tags/features/vehicle_registration/data/repositories/vehicle_registration_repository.dart';
import 'package:mine_tags/features/vehicle_registration/data/repositories/payment_repository.dart';
import 'package:mine_tags/features/dashboard/data/services/dashboard_service.dart';
import 'package:mine_tags/features/vehicle_registration/data/models/registration_model.dart';
import 'package:mine_tags/features/auth/presentation/pages/loginscreen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/internet_service.dart';
import '../../../../core/storage/session_manager.dart';
import '../../../../core/sync/sync_manager.dart';
import 'billdesk_webview.dart';

class Registrationscreen extends StatefulWidget {
  const Registrationscreen({super.key});
  @override
  State<Registrationscreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<Registrationscreen> {
  // ==========================================
  // CONTROLLERS & SERVICES
  // ==========================================
  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _qrController = TextEditingController();
  final TextEditingController _engineController = TextEditingController();
  final TextEditingController _chassisController = TextEditingController();

  final VehicleRegistrationRepository _repository = VehicleRegistrationRepository();
  final DashboardService _dashboardService = DashboardService();
  final ImagePicker _picker = ImagePicker();

  // ==========================================
  // STATE VARIABLES
  // ==========================================
  double? _latitude;
  double? _longitude;
  List<File?> _images = [null, null, null];
  
  // Dashboard Data
  String _totalCount = "0";
  String _cashCount = "0";
  String _onlineCount = "0";
  String _offlineAmt = "0";
  String _onlineAmt = "0";
  String _totalAmt = "0";
  
  bool _isDashboardExpanded = false;
  bool _showPaymentSection = false;
  bool _hasInternet = false;
  bool _isLoading = false;
  bool _isFetchingLocation = false;
  
  String _selectedMethod = "Cash";
  String _billdeskTransactionId = "";
  String? _username = "";

  // Image Hex Data
  String _documentID1 = "";
  String _documentID2 = "";
  String? _documentID3;

  late VoidCallback _dashboardListener;
  final Color _darkText = const Color(0xFF1E293B);
  String _appVersion = "";
  String _buildNumber = "";
  PaymentState _paymentState = PaymentState.idle;
  // ==========================================
  // LIFECYCLE METHODS
  // ==========================================
  @override
  void initState() {
    super.initState();
    _initializeScreen();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();

    if (!mounted) return;

    setState(() {
      _appVersion = packageInfo.version;
      _buildNumber = packageInfo.buildNumber;
    });
  }

  void _initializeScreen() {
    SyncManager.refreshPendingCount();

    _vehicleController.text = "UK";
    _mobileController.text = "9988776655";

    _vehicleController.addListener(_formatVehicleNo);

    _getCurrentLocation();
    _checkInternetForPayment();
    _loadDashboardData();

    _dashboardListener = () => _loadDashboardData();
    SyncManager.dashboardRefreshNotifier.addListener(_dashboardListener);
  }

  @override
  void dispose() {
    SyncManager.dashboardRefreshNotifier.removeListener(_dashboardListener);
    _vehicleController.dispose();
    _mobileController.dispose();
    _qrController.dispose();
    _engineController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  // ==========================================
  // CORE LOGIC METHODS
  // ==========================================
  void _formatVehicleNo() {
    String text = _vehicleController.text.toUpperCase();
    if (!text.startsWith("UK")) {
      String value = text.replaceAll("UK", "");
      _vehicleController.value = TextEditingValue(
        text: "UK$value",
        selection: TextSelection.collapsed(offset: ("UK$value").length),
      );
    }
  }

  Future<void> _checkInternetForPayment() async {
    bool internet = await InternetService().hasInternetAccess();
    if (mounted) {
      setState(() {
        _hasInternet = internet;
        _selectedMethod = internet ? "Online" : "Cash";
        _updatePaymentVisibility();
      });
    }
  }

  void _updatePaymentVisibility() {
    setState(() {
      _showPaymentSection = _uploadedImagesCount >= 3;
    });
  }

  int get _uploadedImagesCount => _images.where((e) => e != null).length;

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
      }
    } catch (e) {
      debugPrint("Location error: $e");
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  // ==========================================
  // DATA METHODS
  // ==========================================
  Future<void> _loadDashboardData() async {
    try {
      _username = await SessionManager().getUsername();
      final result = await _dashboardService.getDashboardDetails(username: _username ?? '');
      if (result.isNotEmpty && mounted) {
        final data = result.first;
        setState(() {
          _cashCount = data.cascnt;
          _onlineCount = data.onlinecnt;
          _totalCount = data.TotalCnt;
          _offlineAmt = data.CashAmt;
          _onlineAmt = data.onlineamt;
          _totalAmt = data.totalamt;
        });
      }
    } catch (e) {
      debugPrint("DASHBOARD ERROR : $e");
    }
  }

  void _validateAndSubmit() async {
    if (_isLoading) return;
    if (_vehicleController.text.trim().length < 10) {
      _showMessage("Enter valid vehicle number (e.g. UK07AB1234)");
      return;
    }
    if (_mobileController.text.trim().length != 10) {
      _showMessage("Enter 10-digit mobile number");
      return;
    }
    if (_qrController.text.isEmpty) {
      _showMessage("Enter Serial Number");
      return;
    }
    if (_uploadedImagesCount < 3) {
      _showMessage("Please upload all 3 documentation images");
      return;
    }

    if(_engineController.text.trim().length < 6){
      _showMessage("Engine No. should be 6 digits");
      return;
    } else if(_engineController.text.isEmpty ){
      _showMessage("Engine No. should not empty");
    }

    if(_chassisController.text.trim().length < 6){
      _showMessage("Chassis No. should be 6 digits");
      return;
    } else if(_chassisController.text.isEmpty ){
      _showMessage("Chassis No. should not empty");
    }

    if (_latitude == null) {
      await _getCurrentLocation();
      if (_latitude == null) {
        _showMessage("Location access required to proceed");
        return;
      }
    }

    if(_selectedMethod == "Cash") {
      _submitRegistration();
    } else {
      _paymentToBilldesk();
    }
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);
    try {
      String locationId = SessionManager().locationId.toString();
      String formattedSerial = _formatSerialNumber(_qrController.text);
      String txnId = _selectedMethod == "Cash" ? "CASH" : (_billdeskTransactionId.isEmpty ? "ONLINE_TXN_ID" : _billdeskTransactionId);

      VehicleRegistrationModel model = VehicleRegistrationModel(
        regID: "0",
        locationID: locationId,
        vehicleNo: _vehicleController.text.trim(),
        mobileNo: _mobileController.text.trim(),
        tagSerialNo: formattedSerial,
        engineno: _engineController.text.trim().isEmpty ? "N/A" : _engineController.text.trim(),
        chassisno: _chassisController.text.trim().isEmpty ? "N/A" : _chassisController.text.trim(),
        documentID1: _documentID1,
        documentID2: _documentID2,
        documentID3: _documentID3 ?? "",
        requestMode: _selectedMethod.toUpperCase(),
        transactionAmt: "129.46",
        transactionID: txnId,
        transactionDate: DateFormat('dd/MM/yyyy').format(DateTime.now()),
        latitude: _latitude.toString(),
        longitude: _longitude.toString(),
        status: "P",
        syncStatus: "P",
        entryBy: _username ?? "",
        flag: "I"
      );

      String response = await _repository.registerVehicle(model: model);
      if (response.toLowerCase().contains("success") || response.toLowerCase().contains("registration")) {
        // await _resetPayment();
        _showSuccessDialog("Registration Completed Successfully");
      } else if (response == "OFFLINE") {
        // await _resetPayment();
        _showSuccessDialog("Registration saved offline. It will sync automatically when internet is available.");
      } else {
        // await _resetPayment();   // <-- add this so payment state doesn't get stuck here either
        _showMessage(response);
      }
    } catch (e) {
      _showMessage("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _paymentToBilldesk() async {
    if (_paymentState != PaymentState.idle) {
      _showMessage("Payment already in progress");
      return;
    }

    _paymentState = PaymentState.creatingOrder;

    try {
      setState(() {
        _isLoading = true;
      });

      PaymentRepository paymentRepository = PaymentRepository();
      final response = await paymentRepository.createOrder(
        _vehicleController.text,
        _mobileController.text,
      );

      setState(() {
        _isLoading = false;
      });

      if (response == null || response == "FAILED") {
        await _resetPayment();
        _showMessage("Unable to create payment order");
        return;
      }

      await PaymentSession.save(response!.bdorderid);
      _billdeskTransactionId = response.bdorderid;
      _paymentState = PaymentState.paymentInProgress;

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BillDeskWebView(paymentResponse: response),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        _paymentState = PaymentState.registering;
        await _submitRegistration();
      } else {
        await _resetPayment(); // <-- was missing await
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      await _resetPayment();
      _showMessage(e.toString());
    }
  }


  Future<void> _resetPayment() async {

    _billdeskTransactionId = "";

    _paymentState = PaymentState.idle;

    _isLoading = false;

    await PaymentSession.clear();
    //
    // if(mounted){
    //
    //   setState((){});
    //
    // }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Registrationscreen()));
  }

  String _formatSerialNumber(String value) {
    value = value.trim();
    if (value.startsWith("MT")) return value;
    return "MT${value.padLeft(6, '0')}";
  }

  // ==========================================
  // IMAGE HANDLING
  // ==========================================
  Future<void> _pickImage(ImageSource source, int index) async {
    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 85);
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);
    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      imageFile.absolute.path,
      "${imageFile.path}_compressed.jpg",
      quality: 60,
    );

    if (compressedFile == null) return;
    File finalImage = File(compressedFile.path);
    String hex = await _convertImageToHex(finalImage);

    setState(() {
      _images[index] = finalImage;
      if (index == 0) _documentID1 = hex;
      else if (index == 1) _documentID2 = hex;
      else if (index == 2) _documentID3 = hex;
      _updatePaymentVisibility();
    });
  }

  Future<String> _convertImageToHex(File imageFile) async {
    List<int> bytes = await imageFile.readAsBytes();
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }

  // ==========================================
  // UI COMPONENTS (PRIVATE)
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _paymentState == PaymentState.idle,

      onPopInvokedWithResult: (didPop,result) async {
        if(didPop) return;

        final exit = await showDialog<bool>(context: context, builder:(_){
            return AlertDialog(
              title: Text("Cancel Payment?"),
              content: Text("Payment is still in progress.\n\nDo you really want to cancel?"),
              actions:[
                TextButton(
                  onPressed:(){
                    Navigator.pop(context, false,);},
                  child: Text("Continue"),
                ),

                ElevatedButton(
                  onPressed:(){
                    Navigator.pop(context, true,);
                    },
                  child: Text("Cancel Payment"),
                )
              ],
            );
          },
        );
        if(exit==true){
          await _resetPayment();
          Navigator.pop(context);
        }
      },

      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            _buildHeaderBackground(),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "Version $_appVersion",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                    ),
                    const SizedBox(height: 10),

                    _buildDashboard(),
                    const SizedBox(height: 20),
                    _buildRegistrationForm(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: MyColors.primaryColor,
      centerTitle: true,
      title: const Text("Registration", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
      actions: [
        IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.white), onPressed: _showLogoutDialog),
      ],
    );
  }

  Widget _buildHeaderBackground() {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: MyColors.primaryColor,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
    );
  }

  Widget _buildDashboard() {
    String location = SessionManager().locationName.toString();
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isDashboardExpanded = !_isDashboardExpanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.analytics_rounded, color: MyColors.primaryColor, size: 22),
                  const SizedBox(width: 12),
                  Expanded(child: Text("Dashboard: $location", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)))),
                  AnimatedRotation(turns: _isDashboardExpanded ? 0.5 : 0, duration: const Duration(milliseconds: 200), child: const Icon(Icons.expand_more, color: Colors.grey)),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _isDashboardExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildStatTile("Total", _totalCount, MyColors.primaryColor),
                      const SizedBox(width: 8),
                      _buildStatTile("Cash", _cashCount, Colors.orange),
                      const SizedBox(width: 8),
                      _buildStatTile("Online", _onlineCount, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildStatTile("Total Amt", "₹$_totalAmt", MyColors.primaryColor),
                      const SizedBox(width: 8),
                      _buildStatTile("Cash Amt", "₹$_offlineAmt", Colors.orange),
                      const SizedBox(width: 8),
                      _buildStatTile("UPI Amt", "₹$_onlineAmt", Colors.green),
                    ],
                  ),
                  _buildSyncIndicator(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.1))),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black54)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncIndicator() {
    return ValueListenableBuilder<int>(
      valueListenable: SyncManager.pendingCountNotifier,
      builder: (context, count, _) {
        if (count < 1) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: ValueListenableBuilder<bool>(
            valueListenable: SyncManager.syncingNotifier,
            builder: (context, syncing, _) {
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(syncing ? Icons.sync : Icons.cloud_off, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(syncing ? "Syncing pending data..." : "Offline: $count records pending", style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRegistrationForm() {
    return Card(
        color: Colors.white,
        surfaceTintColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Vehicle Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkText)),
            const SizedBox(height: 16),
            _buildInputField(_vehicleController, "Vehicle Registration Number", Icons.directions_car_outlined, maxLength: 10),
            _buildInputField(_mobileController, "Mobile Number", Icons.phone_android_outlined, keyboardType: TextInputType.phone, maxLength: 10),
            _buildInputField(_qrController, "Serial Number", Icons.qr_code_scanner_outlined, keyboardType: TextInputType.number, maxLength: 6),
            Row(
              children: [
                Expanded(child: _buildInputField(_engineController, "Engine No.", Icons.settings_outlined, maxLength: 6)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField(_chassisController, "Chassis No.", Icons.build_circle_outlined, maxLength: 6)),
              ],
            ),
            const SizedBox(height: 24),
            Text("Documentation", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkText)),
            const Text("All 3 photographs are mandatory", style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildLabeledImagePicker(0, "Wheel"),
                const SizedBox(width: 10),
                _buildLabeledImagePicker(1, "Windshield"),
                const SizedBox(width: 10),
                _buildLabeledImagePicker(2, "Plate"),
              ],
            ),
            if (_showPaymentSection) _buildPaymentArea(),
            const SizedBox(height: 32),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text, int? maxLength}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(icon, color: MyColors.primaryColor, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: MyColors.primaryColor)),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          counterText: "",
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildLabeledImagePicker(int index, String label) {
    bool isLocked = index > 0 && _images[index - 1] == null;
    return Expanded(
      child: Column(
        children: [
          GestureDetector(
            onTap: isLocked ? () => _showMessage("Please upload previous image first") : () => _handleImageSelection(index),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isLocked ? Colors.grey.shade100 : Colors.grey.shade200),
                ),
                child: _images[index] != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(_images[index]!, fit: BoxFit.cover))
                    : Icon(isLocked ? Icons.lock_outline : Icons.add_a_photo_outlined, color: isLocked ? Colors.grey.shade300 : MyColors.primaryColor, size: 24),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  void _handleImageSelection(int index) {
    if (_images[index] != null) {
      _showImageActionSheet(index);
    } else {
      _showPickerSourceSheet(index);
    }
  }

  Widget _buildPaymentArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text("Payment Method", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkText)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              _buildPaymentToggle("Online", Icons.language_rounded),
              _buildPaymentToggle("Cash", Icons.payments_outlined),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildPaymentDetailsBox(),
      ],
    );
  }

  Widget _buildPaymentToggle(String method, IconData icon) {
    bool isSelected = _selectedMethod == method;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMethod = method),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: isSelected ? MyColors.primaryColor : Colors.grey),
            const SizedBox(width: 8),
            Text(method, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? MyColors.primaryColor : Colors.grey, fontSize: 14)),
          ]),
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsBox() {
    bool isOnline = _selectedMethod == "Online";
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (isOnline ? Colors.green : Colors.orange).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: (isOnline ? Colors.green : Colors.orange).withOpacity(0.1)),
      ),
      child: Row(children: [
        Icon(isOnline ? Icons.info_outline : Icons.warning_amber_rounded, size: 18, color: isOnline ? Colors.green : Colors.orange),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            isOnline ? "Fee ₹129.46 will be collected via online gateway." : "Fee ₹129.46 needs to be collected in cash.",
            style: TextStyle(color: isOnline ? Colors.green.shade800 : Colors.orange.shade800, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ]),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: MyColors.primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
        onPressed: (_isLoading || _isFetchingLocation) ? null : _validateAndSubmit,
        child: _isLoading
            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(_selectedMethod == "Cash" ? "SUBMIT REGISTRATION" : "CONTINUE TO PAYMENT", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  // ==========================================
  // DIALOGS & ACTION SHEETS
  // ==========================================
  void _showPickerSourceSheet(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: ListTile(
          leading: Icon(Icons.camera_alt_outlined, color: MyColors.primaryColor),
          title: const Text("Capture Photo"),
          onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera, index); }
        )
      ),
    );
  }

  void _showImageActionSheet(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.all(20), child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(_images[index]!, height: 220, width: double.infinity, fit: BoxFit.cover))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() { _images[index] = null; _updatePaymentVisibility(); });
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text("Remove Image"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50, foregroundColor: Colors.red, elevation: 0)
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MyColors.primaryColor, foregroundColor: Colors.white),
            onPressed: () async {
              await SessionManager().logout();
              if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
            },
            child: const Text("Yes")
          )
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Success"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetForm();
              _loadDashboardData();
            },
            child: const Text("OK")
          )
        ],
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================
  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  void _resetForm() {
    _vehicleController.text = "UK";
    _qrController.clear();
    _engineController.clear();
    _chassisController.clear();
    _mobileController.text = "9988776655";
    _documentID1 = "";
    _documentID2 = "";
    _documentID3 = null;
    setState(() {
      _images = [null, null, null];
      _showPaymentSection = false;
    });
  }
}



enum PaymentState {
  idle,
  creatingOrder,
  openingGateway,
  paymentInProgress,
  verifying,
  registering,
  success,
  failed,
  cancelled,
}


class PaymentSession {

  static const _orderKey = "pending_order";
  static const _stateKey = "payment_state";

  static Future<void> save(String orderId) async {

    final pref = await SharedPreferences.getInstance();

    await pref.setString(_orderKey, orderId);
    await pref.setString(_stateKey, "paymentInProgress");
  }

  static Future<String?> orderId() async {

    final pref = await SharedPreferences.getInstance();

    return pref.getString(_orderKey);
  }

  static Future<bool> isPending() async {

    final pref = await SharedPreferences.getInstance();

    return pref.getString(_stateKey) ==
        "paymentInProgress";
  }

  static Future<void> clear() async {

    final pref = await SharedPreferences.getInstance();

    await pref.remove(_orderKey);
    await pref.remove(_stateKey);
  }
}