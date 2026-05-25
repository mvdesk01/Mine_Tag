import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mine_tags/screens/splashscreen.dart';
import 'package:mine_tags/service/internet_provider.dart';
import 'package:mine_tags/service/internet_service.dart';
import 'package:mine_tags/service/session_manager.dart';
import 'package:provider/provider.dart';


final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await initialize();
  HttpOverrides.global = MyHttpOverrides();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InternetProvider()),
      ],
      child: const MyApp(),
    ),
  );
  //runApp(const MyApp());
}

Future<void> initialize() async {
  await SessionManager().init();

}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  State<MyApp> createState()=> _MyAppstate();
}

  class _MyAppstate extends State<MyApp>{

    @override
    void initState() {

      super.initState();

      // WidgetsBinding.instance
      //     .addPostFrameCallback((_) {
      //
      //   // ===================================
      //   // START INTERNET LISTENER
      //   // ===================================
      //
      //   // InternetService()
      //   //     .startListening(context);
      //
      //   // ===================================
      //   // CHECK INTERNET ON APP START
      //   // ===================================
      //
      //   // InternetService()
      //   //     .checkInternetAndProceed(
      //   //     context);
      //
      //   print(
      //       "INTERNET SERVICE STARTED");
      // });
    }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mine_tags',
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      navigatorKey: appNavigatorKey,
      // themeMode:
      // themeNotifier.isDark ? ThemeMode.dark : ThemeMode.light,
      home:  Splashscreen(),
    );
  }
}
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

