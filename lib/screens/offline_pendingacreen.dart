// import 'package:flutter/material.dart';
// import 'package:mine_tags/databse/databasehelper.dart';
// import 'package:mine_tags/service/MyColors.dart';
//
// class OfflinePendingScreen extends StatefulWidget {
//   const OfflinePendingScreen({super.key});
//
//   @override
//   State<OfflinePendingScreen> createState() =>
//       _OfflinePendingScreenState();
// }
//
// class _OfflinePendingScreenState
//     extends State<OfflinePendingScreen> {
//
//   int pendingCount = 0;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loadPendingCount();
//   }
//
//   Future<void> loadPendingCount() async {
//
//     //final db = await DatabaseHelper.instance.database;
//     final db = await DBHelper.instance.databse;
//
//     final result = await db.rawQuery(
//       "SELECT COUNT(*) as count FROM vehicle_registration WHERE syncStatus = P",
//     );
//
//     setState(() {
//       pendingCount = result.first["count"] as int;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//
//       backgroundColor: const Color(0xFFF5F7FB),
//
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: MyColors.primaryColor,
//         title: const Text(
//           "Offline Pending Data",
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//
//       body: Center(
//         child: Container(
//           margin: const EdgeInsets.all(20),
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(22),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//
//               Icon(
//                 Icons.cloud_off_rounded,
//                 size: 70,
//                 color: MyColors.primaryColor,
//               ),
//
//               const SizedBox(height: 20),
//
//               const Text(
//                 "Pending Offline Sync",
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 14,
//                 ),
//                 decoration: BoxDecoration(
//                   color: MyColors.primaryColor.withOpacity(0.08),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Text(
//                   pendingCount.toString(),
//                   style: TextStyle(
//                     fontSize: 34,
//                     fontWeight: FontWeight.bold,
//                     color: MyColors.primaryColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }