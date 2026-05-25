
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mine_tags/databse/repository/location_service_repository.dart';
import 'package:mine_tags/databse/repository/login_service_repository.dart';
import 'package:mine_tags/model/location_model.dart';
import 'package:mine_tags/model/location_service.dart';
import 'package:mine_tags/screens/registrationscreen.dart';
import 'package:mine_tags/service/MyColors.dart';
import 'package:mine_tags/service/session_manager.dart';

class LoginScreen extends StatefulWidget{

  const LoginScreen({super.key});

  State<LoginScreen> createState()=> _LoginScreenState();

}

/*
class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernamecontroller = TextEditingController();
  final TextEditingController passwordcontroller = TextEditingController();

  // final LocationService _locationService = LocationService();

  final LocationRepository _locationRepository = LocationRepository();
  final AuthRepository _authRepository = AuthRepository();

  List<LocationModel> locationList = [];

  LocationModel? selectedLocation;
  bool isPasswordVisible = false;

  bool isLoading = false;
  void initState() {
    super.initState();
    getLocations();
  }

  Future<void> getLocations() async {
    try {
      setState(() {
        isLoading = true;
      });

      // final data = await _locationService.getLocations();
      final data =
      await _locationRepository.getLocations();

      setState(() {
        locationList = data;
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString(),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    // return Scaffold(
    //   backgroundColor: const Color(0xffF5F7FB),
    //
    //   body: SafeArea(
    //     child: Center(
    //       child: SingleChildScrollView(
    //         padding: const EdgeInsets.symmetric(horizontal: 24),
    //
    //         child: Container(
    //           padding: const EdgeInsets.all(24),
    //
    //           decoration: BoxDecoration(
    //             color: Colors.white,
    //             borderRadius: BorderRadius.circular(24),
    //             boxShadow: [
    //               BoxShadow(
    //                 blurRadius: 12,
    //                 color: Colors.black.withOpacity(0.08),
    //                 offset: const Offset(0, 4),
    //               ),
    //             ],
    //           ),
    //
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.stretch,
    //
    //             children: [
    //
    //               // ===================================
    //               // LOGO
    //               // ===================================
    //
    //               Container(
    //                 height: 90,
    //                 width: 90,
    //
    //                 decoration: BoxDecoration(
    //                   color: Colors.blue.shade50,
    //                   shape: BoxShape.circle,
    //                 ),
    //
    //                 child: const Icon(
    //                   Icons.lock_outline_rounded,
    //                   size: 45,
    //                   color: Colors.blue,
    //                 ),
    //               ),
    //
    //               const SizedBox(height: 20),
    //
    //               const Text(
    //                 "Welcome",
    //                 textAlign: TextAlign.center,
    //
    //                 style: TextStyle(
    //                   fontSize: 28,
    //                   fontWeight: FontWeight.bold,
    //                 ),
    //               ),
    //
    //               const SizedBox(height: 8),
    //
    //               Text(
    //                 "Login to continue",
    //                 textAlign: TextAlign.center,
    //
    //                 style: TextStyle(
    //                   fontSize: 15,
    //                   color: Colors.grey.shade600,
    //                 ),
    //               ),
    //
    //               const SizedBox(height: 35),
    //
    //               // ===================================
    //               // USERNAME
    //               // ===================================
    //
    //               TextField(
    //                 controller: usernamecontroller,
    //
    //                 decoration: InputDecoration(
    //                   hintText: "Enter Username",
    //
    //                   prefixIcon: const Icon(
    //                     Icons.person_outline,
    //                   ),
    //
    //                   filled: true,
    //                   fillColor: Colors.grey.shade100,
    //
    //                   contentPadding:
    //                   const EdgeInsets.symmetric(
    //                     vertical: 18,
    //                   ),
    //
    //                   border: OutlineInputBorder(
    //                     borderRadius:
    //                     BorderRadius.circular(16),
    //                     borderSide: BorderSide.none,
    //                   ),
    //                 ),
    //               ),
    //
    //               const SizedBox(height: 18),
    //
    //               // ===================================
    //               // PASSWORD
    //               // ===================================
    //
    //               TextField(
    //                 controller: passwordcontroller,
    //                 obscureText: true,
    //
    //                 decoration: InputDecoration(
    //                   hintText: "Enter Password",
    //
    //                   prefixIcon: const Icon(
    //                     Icons.lock_outline,
    //                   ),
    //
    //                   filled: true,
    //                   fillColor: Colors.grey.shade100,
    //
    //                   contentPadding:
    //                   const EdgeInsets.symmetric(
    //                     vertical: 18,
    //                   ),
    //
    //                   border: OutlineInputBorder(
    //                     borderRadius:
    //                     BorderRadius.circular(16),
    //                     borderSide: BorderSide.none,
    //                   ),
    //                 ),
    //               ),
    //
    //               const SizedBox(height: 18),
    //
    //               // ===================================
    //               // LOCATION DROPDOWN
    //               // ===================================
    //
    //               DropdownButtonFormField<LocationModel>(
    //                 value: selectedLocation,
    //                 isExpanded: true,
    //
    //                 decoration: InputDecoration(
    //                   hintText: "Select Location",
    //
    //                   prefixIcon: const Icon(
    //                     Icons.location_on_outlined,
    //                   ),
    //
    //                   filled: true,
    //                   fillColor: Colors.grey.shade100,
    //
    //                   border: OutlineInputBorder(
    //                     borderRadius:
    //                     BorderRadius.circular(16),
    //                     borderSide: BorderSide.none,
    //                   ),
    //                 ),
    //
    //                 items: locationList.map((location) {
    //
    //                   return DropdownMenuItem<LocationModel>(
    //                     value: location,
    //
    //                     child: Text(
    //                       location.locationName,
    //                     ),
    //                   );
    //
    //                 }).toList(),
    //
    //                 onChanged: (value) {
    //                   setState(() {
    //                     selectedLocation = value;
    //                   });
    //                 },
    //               ),
    //
    //               const SizedBox(height: 30),
    //
    //               // ===================================
    //               // LOGIN BUTTON
    //               // ===================================
    //
    //               SizedBox(
    //                 height: 58,
    //
    //                 child: ElevatedButton(
    //
    //                   style: ElevatedButton.styleFrom(
    //                     backgroundColor: Colors.black,
    //
    //                     elevation: 0,
    //
    //                     shape: RoundedRectangleBorder(
    //                       borderRadius:
    //                       BorderRadius.circular(18),
    //                     ),
    //                   ),
    //
    //                   onPressed: isLoading
    //                       ? null
    //                       : () {
    //                     _validation();
    //                   },
    //
    //                   child: isLoading
    //                       ? const SizedBox(
    //                     height: 24,
    //                     width: 24,
    //
    //                     child: CircularProgressIndicator(
    //                       color: Colors.white,
    //                       strokeWidth: 2,
    //                     ),
    //                   )
    //                       : const Text(
    //                     "Login",
    //
    //                     style: TextStyle(
    //                       fontSize: 18,
    //                       fontWeight: FontWeight.w600,
    //                       color: Colors.white,
    //                     ),
    //                   ),
    //                 ),
    //               )
    //             ],
    //           ),
    //         ),
    //       ),
    //     ),
    //   ),
    // );
    return Scaffold(

      body: Stack(

        children: [

          // =====================================
          // BACKGROUND IMAGE
          // =====================================

          Positioned.fill(

            child: Image.asset(

              "assets/loginbackground.jpeg",

              fit: BoxFit.cover,
            ),
          ),

          // =====================================
          // OPACITY OVERLAY
          // =====================================

          Positioned.fill(

            child: Container(

              color: Colors.black.withOpacity(0.45),
            ),
          ),

          // =====================================
          // LOGIN UI
          // =====================================

          SafeArea(

            child: Center(

              child: SingleChildScrollView(

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 24,
                ),

                child: Container(

                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(

                    color: Colors.white.withOpacity(0.75),
                    // color: MyColors.backgroundColor.withOpacity(0.75),

                    borderRadius:
                    BorderRadius.circular(24),

                    boxShadow: [

                      BoxShadow(

                        blurRadius: 12,

                        color:
                        Colors.black.withOpacity(0.15),

                        offset:
                        const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                    children: [

                      // ===================================
                      // LOGO
                      // ===================================

                      Container(

                        height: 90,
                        width: 90,

                        decoration: BoxDecoration(

                          color: Colors.blue.shade50,

                          shape: BoxShape.circle,
                        ),

                        child: const Icon(

                          Icons.lock_outline_rounded,

                          size: 45,

                          color: Colors.blue,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(

                        "Welcome",

                        textAlign: TextAlign.center,

                        style: TextStyle(

                          fontSize: 28,

                          fontWeight:
                          FontWeight.bold,
                          color: MyColors.primaryColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(

                        "Login to continue",

                        textAlign: TextAlign.center,

                        style: TextStyle(

                          fontSize: 15,

                          color: MyColors.primaryColor,
                        ),
                      ),

                      const SizedBox(height: 35),

                      // ===================================
                      // USERNAME
                      // ===================================

                      TextField(

                        controller:
                        usernamecontroller,

                        decoration:
                        InputDecoration(

                          hintText:
                          "Enter Username",

                          prefixIcon: const Icon(
                            Icons.person_outline,
                          ),

                          filled: true,

                          fillColor:
                          Colors.grey.shade100,

                          contentPadding:
                          const EdgeInsets.symmetric(
                            vertical: 18,
                          ),

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius.circular(16),

                            borderSide:
                            BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ===================================
                      // PASSWORD
                      // ===================================

                      TextField(

                        controller: passwordcontroller,

                        obscureText: !isPasswordVisible,

                        decoration: InputDecoration(

                          hintText: "Enter Password",

                          prefixIcon: const Icon(
                            Icons.lock_outline,
                          ),

                          // ===================================
                          // EYE ICON
                          // ===================================

                          suffixIcon: IconButton(

                            onPressed: () {

                              setState(() {

                                isPasswordVisible =
                                !isPasswordVisible;
                              });
                            },

                            icon: Icon(

                              isPasswordVisible

                                  ? Icons.visibility_off

                                  : Icons.visibility,
                            ),
                          ),

                          filled: true,

                          fillColor: Colors.grey.shade100,

                          contentPadding:
                          const EdgeInsets.symmetric(
                            vertical: 18,
                          ),

                          border: OutlineInputBorder(

                            borderRadius:
                            BorderRadius.circular(16),

                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ===================================
                      // LOCATION DROPDOWN
                      // ===================================

                      DropdownButtonFormField<
                          LocationModel>(

                        value: selectedLocation,

                        isExpanded: true,

                        decoration:
                        InputDecoration(

                          hintText:
                          "Select Location",

                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
                          ),

                          filled: true,

                          fillColor:
                          Colors.grey.shade100,

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius.circular(16),

                            borderSide:
                            BorderSide.none,
                          ),
                        ),

                        items:
                        locationList.map((location) {

                          return DropdownMenuItem<
                              LocationModel>(

                            value: location,

                            child: Text(
                              location.locationName,
                            ),
                          );

                        }).toList(),

                        onChanged: (value) {

                          setState(() {

                            selectedLocation =
                                value;
                          });
                        },
                      ),

                      const SizedBox(height: 30),

                      // ===================================
                      // LOGIN BUTTON
                      // ===================================

                      SizedBox(

                        height: 58,

                        child: ElevatedButton(

                          style:
                          ElevatedButton.styleFrom(

                            backgroundColor: MyColors.primaryColor,

                            elevation: 0,

                            shape:
                            RoundedRectangleBorder(

                              borderRadius:
                              BorderRadius.circular(18),
                            ),
                          ),

                          onPressed: isLoading
                              ? null
                              : () {
                            _validation();
                          },

                          child: isLoading

                              ? const SizedBox(

                            height: 24,
                            width: 24,

                            child:
                            CircularProgressIndicator(

                              color:
                              Colors.white,

                              strokeWidth: 2,
                            ),
                          )

                              : const Text(

                            "Login",

                            style: TextStyle(

                              fontSize: 18,

                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _validation() async {

    String username =
    usernamecontroller.text.trim();

    String password =
    passwordcontroller.text.trim();

    if (username.isEmpty) {

      Fluttertoast.showToast(
        msg: "Enter Username",
      );

      return;
    }

    if (password.isEmpty) {

      Fluttertoast.showToast(
        msg: "Enter Password",
      );

      return;
    }

    if (selectedLocation == null) {

      Fluttertoast.showToast(
        msg: "Select Location",
      );

      return;
    }

    try {

      setState(() {
        isLoading = true;
      });

      // ======================================
      // LOGIN API / OFFLINE LOGIN
      // ======================================

      final user =
      await _authRepository.login(
        username: username,
        password: password,
      );

      // ======================================
      // LOGIN FAILED
      // ======================================

      if (user == null) {

        Fluttertoast.showToast(
          msg: "Invalid Credentials",
        );

        return;
      }

      // ======================================
      // SAVE LOGIN SESSION
      // ======================================

      await SessionManager().saveLoginSession(
        username: username,
        password: password,
      );

      // ======================================
      // SAVE LOCATION SESSION
      // ======================================

      await SessionManager().saveLocation(
        locationId: selectedLocation!.locationID,
        locationName:
        selectedLocation!.locationName,
      );

      Fluttertoast.showToast(
        msg: "Login Successful",
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (context) =>
              Registrationscreen(),
        ),
      );

    } catch (e) {

      print("LOGIN ERROR : $e");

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

}
*/


class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernamecontroller = TextEditingController();
  final TextEditingController passwordcontroller = TextEditingController();

  // final LocationService _locationService = LocationService();

  final LocationRepository _locationRepository = LocationRepository();
  final AuthRepository _authRepository = AuthRepository();

  List<LocationModel> locationList = [];

  LocationModel? selectedLocation;
  bool isPasswordVisible = false;

  bool isLoading = false;
  void initState() {
    super.initState();
    getLocations();
  }

  Future<void> getLocations() async {
    try {
      setState(() {
        isLoading = true;
      });

      // final data = await _locationService.getLocations();
      final data =
      await _locationRepository.getLocations();

      setState(() {
        locationList = data;
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString(),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Main Body Scroll Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand / Security Aesthetic Identity Container
                    Center(
                      child: Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          color: MyColors.primaryColor.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_person_outlined,
                          size: 48,
                          color: MyColors.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Welcome Header Text Components
                    const Text(
                      "Welcome ",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Login to access your dashboard metrics",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Username Input Component
                    Text(
                      "Username",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: usernamecontroller,
                      style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: "Enter your username",
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                        prefixIcon: Icon(Icons.person_outline_rounded, color: MyColors.primaryColor, size: 22),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: MyColors.primaryColor, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Password Input Component
                    Text(
                      "Password",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordcontroller,
                      obscureText: !isPasswordVisible,
                      style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: "Enter your password",
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: MyColors.primaryColor, size: 22),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                          icon: Icon(
                            isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                            color: Colors.grey.shade500,
                            size: 22,
                          ),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: MyColors.primaryColor, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Location Menu Selection Component
                    Text(
                      "Assigned Location",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<LocationModel>(
                      value: selectedLocation,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 15, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: "Select regional location",
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                        prefixIcon: Icon(Icons.location_on_outlined, color: MyColors.primaryColor, size: 22),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: MyColors.primaryColor, width: 2),
                        ),
                      ),
                      items: locationList.map((location) {
                        return DropdownMenuItem<LocationModel>(
                          value: location,
                          child: Text(location.locationName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedLocation = value;
                        });
                      },
                    ),
                    const SizedBox(height: 36),

                    // Action Execution Submission Component
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyColors.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: isLoading
                            ? null
                            : () {
                          _validation();
                        },
                        child: const Text(
                          "Sign In",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Full-Screen Intercepting Processing Spinner Overlay
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.25),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CircularProgressIndicator(
                    color: MyColors.primaryColor,
                    strokeWidth: 3.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _validation() async {
    String username =
    usernamecontroller.text.trim();

    String password =
    passwordcontroller.text.trim();

    if (username.isEmpty) {
      Fluttertoast.showToast(
        msg: "Enter Username",
      );
      return;
    }

    if (password.isEmpty) {
      Fluttertoast.showToast(
        msg: "Enter Password",
      );
      return;
    }

    if (selectedLocation == null) {
      Fluttertoast.showToast(
        msg: "Select Location",
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final user =
      await _authRepository.login(
        username: username,
        password: password,
      );

      if (user == null) {
        Fluttertoast.showToast(
          msg: "Invalid Credentials",
        );
        return;
      }

      await SessionManager().saveLoginSession(
        username: username,
        password: password,
      );

      await SessionManager().saveLocation(
        locationId: selectedLocation!.locationID,
        locationName:
        selectedLocation!.locationName,
      );

      Fluttertoast.showToast(
        msg: "Login Successful",
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              Registrationscreen(),
        ),
      );

    } catch (e) {
      print("LOGIN ERROR : $e");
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
}
