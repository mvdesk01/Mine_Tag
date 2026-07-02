import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:mine_tags/features/vehicle_registration/presentation/pages/registrationscreen.dart';
import 'package:mine_tags/core/network/internet_provider.dart';
import 'package:provider/provider.dart';

import '../../features/auth/data/datasources/login_local_datasource.dart';
import '../../features/auth/data/datasources/login_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/pages/loginscreen.dart';
import '../network/internet_service.dart';
import '../storage/session_manager.dart';
import '../sync/sync_manager.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});


  @override
  State<Splashscreen> createState() => _Splashscreenstate();

}
class _Splashscreenstate extends State<Splashscreen>{
  bool _waitingForInternet = false;
  bool _hasInitialInternet = false;
  VoidCallback? _internetListener;
  Timer? _splashTimer;
  Timer? _initialTimeoutTimer;

  @override
  void initState() {

    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      InternetService().startListening();

      unawaited(

        SyncManager.startBackgroundSync(),
      );

      InternetService()
          .checkInternetAndProceed(
          context);
    });

    Future.delayed(
      const Duration(milliseconds: 100),
          () {

        if (mounted) {

          _checkInitialInternet();
        }
      },
    );
  }


  // Future<void> _checkInitialInternet() async {
  //   final hasConnection = await InternetConnectionChecker.instance.hasConnection;
  //
  //   if (!mounted) return;
  //
  //   setState(() {
  //     _hasInitialInternet = hasConnection;
  //   });
  //
  //   final internetProvider = context.read<InternetProvider>();
  //   internetProvider.setInternetStatus(hasConnection);
  //
  //   if (hasConnection) {
  //     _startSplashNavigationTimer();
  //   } else {
  //     // 🔥 SHOW GLOBAL DIALOG ON SPLASH
  //     //NetworkListener.showGlobalDialog();
  //
  //     // Continue your existing logic (unchanged)
  //     _waitForInternetOrTimeout();
  //   }
  // }
  Future<void> _checkInitialInternet() async {

    final hasConnection =
    await InternetConnectionChecker
        .instance
        .hasConnection;

    if (!mounted) return;

    context.read<InternetProvider>().setInternetStatus(hasConnection);

    _startSplashNavigationTimer();
  }
  void _waitForInternetOrTimeout() {
    final internetProvider = context.read<InternetProvider>();
    if (_internetListener == null) {
      _internetListener = () {
        // This callback runs whenever InternetProvider notifies (internet status changed)
        if (!mounted) return;

        if (internetProvider.hasInternet && _waitingForInternet) {
          // Internet returned while we were waiting — proceed immediately
          _waitingForInternet = false;
          _cancelTimers();
          _proceedAfterSplash();
        }
      };
//colors: [Color(0xFFB4F0E6), Color(0xFF83CCF1)]

      internetProvider.addListener(_internetListener!);
    }

    _waitingForInternet = true;

    // Fallback: after 30s proceed anyway (so splash doesn't hang forever)
    _initialTimeoutTimer = Timer(const Duration(seconds: 30), () {
      if (!mounted) return;
      if (_waitingForInternet) {
        _waitingForInternet = false;
        _cancelTimers();
        // Keep the provider status as it is (likely false). Proceed.
        _proceedAfterSplash();
      }
    });
  }

  void _startSplashNavigationTimer() {
    // This timer gives the splash a chance to finish animations, etc.
    // If a splash timer is already running, don't start another.
    if (_splashTimer != null && _splashTimer!.isActive) return;

    // Wait for the remainder of splash (e.g., 2300ms)
    _splashTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      // If we were waiting for internet earlier but internet got restored, proceed.
      _proceedAfterSplash();
    });
  }

  Future<void> _proceedAfterSplash() async {
    final internetProvider = context.read<InternetProvider>();
    bool isLogin =
    await SessionManager().isLoggedIn();

        // existing logic (unchanged)
    if (_internetListener != null) {
      internetProvider.removeListener(_internetListener!);
      _internetListener = null;
    }

    //final isRemembered = await SessionManager.isRemembered();
    //final role = await SessionManager.getUserRole();
    if (!mounted) return;

    // if (isRemembered) {
    //   // Navigator.of(context).pushReplacement(
    //   //   MaterialPageRoute(builder: (_) => MainNavigation()),
    //   // );
    //   if (role == "D") {
    //     Navigator.of(context).pushReplacement(
    //       //MaterialPageRoute(builder: (_) => Doctorhomescreen()),
    //       MaterialPageRoute(builder: (_) => DoctorBottomNavScreen()),
    //     );
    //   } else {
    //     Navigator.of(context).pushReplacement(
    //       MaterialPageRoute(builder: (_) => MainNavigation()),
    //     );
    //   }
    // }
    if (isLogin) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Registrationscreen(),
        ),
      );

    } else {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LoginCubit(
      LoginUseCase(
      AuthRepositoryImpl(
        authRemoteDataSource: AuthApiService(),
        authLocalDataSource: AuthLocalService(),
    ),
    ),
    ),
    child: const LoginScreen(),
    )
        ),
      );
    }
    //}
  }

  void _cancelTimers() {
    _splashTimer?.cancel();
    _initialTimeoutTimer?.cancel();
    _splashTimer = null;
    _initialTimeoutTimer = null;
  }

  @override
  void dispose() {
    // Remove provider listener if attached
    if (_internetListener != null) {
      final internetProvider = context.read<InternetProvider>();
      try {
        internetProvider.removeListener(_internetListener!);
      } catch (_) {}
      _internetListener = null;
    }

    _cancelTimers();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              "assets/1.png",
            ),
            fit: BoxFit.cover,
          ),
        ),
          // child: Container(
          //   // Softer overlay gradient making sure input forms stand out clearly
          //   decoration: BoxDecoration(
          //     gradient: LinearGradient(
          //       begin: Alignment.topCenter,
          //       end: Alignment.bottomCenter,
          //       colors: [
          //         Colors.white.withOpacity(0.85),
          //         Colors.white.withOpacity(0.95),
          //       ],
          //     ),
          //   ),
          // )
      ),
    );
  }


}
