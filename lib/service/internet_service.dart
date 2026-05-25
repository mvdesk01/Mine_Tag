import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:mine_tags/service/offline_sync_service.dart';
import 'package:mine_tags/service/sync_manager.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import 'internet_provider.dart';
//again


class InternetService {
  static final InternetService _instance = InternetService._internal();

  factory InternetService() => _instance;

  InternetService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _dialogShown = false;

  // void startListening(BuildContext context) {
  //   if (_subscription != null) return; // prevent duplicates
  //
  //   _subscription = _connectivity.onConnectivityChanged.listen((_) async {
  //     final hasInternet = await hasInternetAccess();
  //
  //     //context.read<InternetProvider>().setInternetStatus(hasInternet);
  //     if (!context.mounted) return;
  //
  //     context.read<InternetProvider>().setInternetStatus(hasInternet);
  //
  //     if (hasInternet) {
  //
  //       // ===================================
  //       // DISMISS INTERNET DIALOG
  //       // ===================================
  //
  //       if (context.mounted) {
  //         _dismissDialog(context);
  //       }
  //       // ===================================
  //       // AUTO SYNC OFFLINE DATA
  //       // ===================================
  //
  //       await OfflineSyncService
  //           .syncPendingData();
  //
  //     } else {
  //
  //       if (context.mounted) {
  //         showNoInternetDialog(context);
  //       }
  //     }
  //   });
  // }
///working with context
/*
  void startListening(BuildContext context) {

    if (_subscription != null) return;

    _subscription =
        _connectivity.onConnectivityChanged.listen((_) async {

          print("CONNECTIVITY CHANGED");

          // wait little for DNS/mobile data
          await Future.delayed(
            const Duration(seconds: 2),
          );

          final hasInternet =
          await hasInternetAccess();

          print("HAS INTERNET : $hasInternet");

          if (!context.mounted) return;

          context
              .read<InternetProvider>()
              .setInternetStatus(hasInternet);

          if (hasInternet) {

            print("INTERNET RESTORED");

            if (context.mounted) {
              _dismissDialog(context);
            }

            // ===================================
            // FORCE SYNC
            // ===================================

            await OfflineSyncService
                .syncPendingData();

          } else {

            print("NO INTERNET");

            if (context.mounted) {
              showNoInternetDialog(context);
            }
          }
        });
  }
*/

  // void startListening() {
  //
  //   if (_subscription != null) return;
  //
  //   _subscription =
  //       _connectivity.onConnectivityChanged.listen((_) async {
  //
  //         print("CONNECTIVITY CHANGED");
  //
  //         await Future.delayed(
  //           const Duration(seconds: 2),
  //         );
  //
  //         final hasInternet =
  //         await hasInternetAccess();
  //
  //         print("HAS INTERNET : $hasInternet");
  //
  //         // ===================================
  //         // GET SAFE GLOBAL CONTEXT
  //         // ===================================
  //
  //         final context =
  //             appNavigatorKey.currentContext;
  //
  //         if (context == null) {
  //
  //           print("GLOBAL CONTEXT NULL");
  //
  //           return;
  //         }
  //
  //         context
  //             .read<InternetProvider>()
  //             .setInternetStatus(hasInternet);
  //
  //         if (hasInternet) {
  //
  //           print("INTERNET RESTORED");
  //
  //           _dismissDialog(context);
  //
  //           // ===================================
  //           // AUTO SYNC
  //           // ===================================
  //
  //           await OfflineSyncService
  //               .syncPendingData();
  //
  //         } else {
  //
  //           print("NO INTERNET");
  //
  //           showNoInternetDialog(context);
  //         }
  //       });
  // }

  void startListening() {

    if (_subscription != null) return;

    _subscription =
        _connectivity.onConnectivityChanged.listen((_) async {

          try {

            print("CONNECTIVITY CHANGED");

            await Future.delayed(
              const Duration(seconds: 2),
            );

            final hasInternet =
            await hasInternetAccess();

            print("HAS INTERNET : $hasInternet");

            // ===================================
            // SAFE GLOBAL CONTEXT
            // ===================================

            final context =
                appNavigatorKey.currentContext;

            if (context == null) {

              print("GLOBAL CONTEXT NULL");

              return;
            }

            // ===================================
            // INTERNET RESTORED
            // ===================================

            if (hasInternet) {

              print("INTERNET RESTORED");

              _dismissDialog(context);

              print("CALLING SYNC");
              //
              // await OfflineSyncService
              //     .syncPendingData();
              unawaited(

                SyncManager.startBackgroundSync(),
              );

            } else {

              print("NO INTERNET");

              showNoInternetDialog(context);
            }

          } catch (e) {

            print(
                "LISTENER ERROR : $e");
          }
        });
  }
  ///new change if required
  // void startListening(BuildContext context) {
  //   if (_subscription != null) return;
  //
  //   _subscription = _connectivity.onConnectivityChanged.listen((_) async {
  //     final hasInternet = await NetworkUtils.safeInternetCheck();
  //
  //     context.read<InternetProvider>().setInternetStatus(hasInternet);
  //
  //     if (hasInternet) {
  //       _dismissDialog(context);
  //     } else {
  //       showNoInternetDialog(context);
  //     }
  //   });
  // }


  // Future<void> checkInternetAndProceed(BuildContext context) async {
  //   try {
  //     bool hasInternet = await hasInternetAccess();
  //     if (!hasInternet) {
  //       print("else: no internet");
  //       showNoInternetDialog(context);
  //     } else {
  //       return;
  //     }
  //   } catch (e) {
  //     debugPrint("Error checking internet: $e");
  //     startListening(); // Restart listener if an error occurs
  //   }
  // }
  Future<void> checkInternetAndProceed(
      BuildContext context) async {

    try {

      bool hasInternet =
      await hasInternetAccess();

      print(
          "INITIAL INTERNET : $hasInternet");

      if (!hasInternet) {

        showNoInternetDialog(context);

      } else {


        // await OfflineSyncService
        //     .syncPendingData();
        unawaited(

          SyncManager.startBackgroundSync(),
        );
      }

    } catch (e) {

      debugPrint(
        "Error checking internet: $e",
      );

      startListening();
    }
  }

  Future<bool> hasInternetAccess() async {
    try {
      // return await InternetConnectionChecker().hasConnection;
      //return await InternetConnectionChecker().instance.hasConnection;
      return await InternetConnectionChecker.instance.hasConnection;
      //return await NetworkUtils.safeInternetCheck();
    } catch (e) {
      debugPrint("Internet check error: $e");
      return false;
    }
  }

  void showNoInternetDialog(BuildContext context) {
    if (_dialogShown) return;
    _dialogShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (dialogContext) =>
            Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(0.1),
                      Colors.blue.withOpacity(0.4)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 60,
                        color: Colors.lightBlueAccent),
                    const SizedBox(height: 20),
                    const Text(
                      "No Internet Connection",
                      style: TextStyle(fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.lightBlueAccent),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Please check your connection and try again.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    const SizedBox(height: 20),
                    Row(

                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,

                      children: [

                        // ===================================
                        // CONTINUE OFFLINE
                        // ===================================

                        ElevatedButton(

                          style:
                          ElevatedButton.styleFrom(

                            backgroundColor:
                            Colors.black,

                            shape:
                            RoundedRectangleBorder(

                              borderRadius:
                              BorderRadius.circular(12),
                            ),

                            padding:
                            const EdgeInsets.symmetric(

                              horizontal: 18,
                              vertical: 10,
                            ),
                          ),

                          onPressed: () {

                            Navigator.pop(dialogContext);

                            _dialogShown = false;

                            // =================================
                            // CONTINUE APP OFFLINE
                            // =================================

                            context
                                .read<InternetProvider>()
                                .setInternetStatus(false);
                          },

                          child: const Text(

                            "Continue Offline",

                            style: TextStyle(

                              color: Colors.white,

                              fontSize: 15,
                            ),
                          ),
                        ),

                        // ===================================
                        // RETRY INTERNET
                        // ===================================

                        ElevatedButton(

                          style:
                          ElevatedButton.styleFrom(

                            backgroundColor:
                            Colors.redAccent,

                            shape:
                            RoundedRectangleBorder(

                              borderRadius:
                              BorderRadius.circular(12),
                            ),

                            padding:
                            const EdgeInsets.symmetric(

                              horizontal: 25,
                              vertical: 10,
                            ),
                          ),

                          onPressed: () async {

                            bool hasInternet =
                            await hasInternetAccess();

                            if (hasInternet) {

                              Navigator.pop(dialogContext);

                              _dialogShown = false;

                              context
                                  .read<InternetProvider>()
                                  .setInternetStatus(true);

                            } else {

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(

                                const SnackBar(

                                  content: Text(
                                    "Still no internet",
                                  ),
                                ),
                              );
                            }
                          },

                          child: const Text(

                            "Retry",

                            style: TextStyle(

                              color: Colors.white,

                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ).then((_) => _dialogShown = false);
    });
  }

  void _dismissDialog(BuildContext context) {
    if (!_dialogShown) return;
    _dialogShown = false;
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  // void stopListening() {
  //   _subscription?.cancel();
  // }
  void stopListening() {

    _subscription?.cancel();

    _subscription = null;
  }
}