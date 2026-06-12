// ==========================================
// vehicle_registration_model.dart
// ==========================================

import 'dart:ui';

class VehicleRegistrationModel {
  int? localId;
  final String regID;
  final String locationID;
  final String vehicleNo;
  final String engineno;
  final String chaisisno;
  final String mobileNo;
  final String tagSerialNo;

  final String documentID1;
  final String documentID2;
  final String documentID3;

  final String requestMode;

  final String transactionAmt;
  final String transactionID;
  final String transactionDate;

  final String latitude;
  final String longitude;

  final String status;

  final String entryBy;
  final String flag;
  final String syncStatus;

  final String? outMsg;

  VehicleRegistrationModel({
    this.localId,
    required this.regID,
    required this.locationID,
    required this.vehicleNo,
    required this.engineno,
    required this.chaisisno,
    required this.mobileNo,
    required this.tagSerialNo,

    required this.documentID1,
    required this.documentID2,
    required this.documentID3,

    required this.requestMode,

    required this.transactionAmt,
    required this.transactionID,
    required this.transactionDate,

    required this.latitude,
    required this.longitude,

    required this.status,

    required this.entryBy,
    required this.flag,
    required this.syncStatus,


    this.outMsg,
  });

  factory VehicleRegistrationModel.fromJson(
      Map<String, dynamic> json) {

    return VehicleRegistrationModel(


      regID: json['RegID']?.toString() ?? "",
      locationID: json['LocationID']?.toString() ?? "",

      vehicleNo:
      json['VehicleNo']?.toString() ?? "",

      engineno: json['EngineNo']?.toString() ?? "",

      chaisisno: json['ChassisNo']?.toString() ?? "",

      mobileNo:
      json['MobileNo']?.toString() ?? "",

      tagSerialNo:
      json['TagSerialNo']?.toString() ?? "",

      documentID1:
      json['DocumentID1']?.toString() ?? "",

      documentID2:
      json['DocumentID2']?.toString() ?? "",

      documentID3:
      json['DocumentID3']?.toString() ?? "",

      requestMode:
      json['RequestMode']?.toString() ?? "",

      transactionAmt:
      json['TransactionAmt']?.toString() ?? "",

      transactionID:
      json['TransactionID']?.toString() ?? "",

      transactionDate:
      json['TransactionDate']?.toString() ?? "",

      latitude:
      json['Latitude']?.toString() ?? "",

      longitude:
      json['Longitude']?.toString() ?? "",

      status:
      json['Status']?.toString() ?? "",

      entryBy:
      json['EntryBy']?.toString() ?? "",
      flag: json['Flag']?.toString() ?? "",
      syncStatus:
      json['syncStatus']?.toString() ?? "",

      outMsg:
      json['OutMsg']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {

    return {

      "RegID": regID,
      "LocationID":locationID,

      "VehicleNo": vehicleNo,
      "EngineNo": engineno,
      "ChassisNo":chaisisno,

      "MobileNo": mobileNo,

      "TagSerialNo": tagSerialNo,

      "DocumentID1": documentID1,

      "DocumentID2": documentID2,

      "DocumentID3": documentID3,

      "RequestMode": requestMode,

      "TransactionAmt": transactionAmt,

      "TransactionID": transactionID,

      "TransactionDate": transactionDate,

      "Latitude": latitude,

      "Longitude": longitude,

      "Status": status,

      "EntryBy": entryBy,
      "Flag":flag
    };
  }

  // Map<String, dynamic> toMap() {
  //
  //   return {
  Map<String, dynamic> toMap() {

    final map = <String, dynamic>{

      "regID": regID,
      "LocationID":locationID,

      "vehicleNo": vehicleNo,
      "engineno":engineno,
      "chaisisno":chaisisno,

      "mobileNo": mobileNo,

      "tagSerialNo": tagSerialNo,

      "documentID1": documentID1,

      "documentID2": documentID2,

      "documentID3": documentID3,

      "requestMode": requestMode,

      "transactionAmt": transactionAmt,

      "transactionID": transactionID,

      "transactionDate": transactionDate,

      "latitude": latitude,

      "longitude": longitude,

      "status": status,

      "entryBy": entryBy,
      "Flag":flag,
      "syncStatus": syncStatus,


      "outMsg": outMsg,
    };
    if (localId != null) {
      map['localId'] = localId;
    }

    return map;
  }
}