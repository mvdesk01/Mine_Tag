class ValidationHelper {

  static bool isusernameValid(String username){
    return username.startsWith("cd");
  }
  static bool ispasswordValid(String password){
    return password.trim().isNotEmpty;
  }
  static bool islocationListValid(String locationname){
    return locationname.trim().isNotEmpty;
  }
  static bool isVehicleValid(String vehicle,) {
    return vehicle.trim().isNotEmpty;
  }
  static bool isMobileValid(String mobile,) {
    return mobile.trim().length==10;
  }
  static bool hasmaxlength(int count){
    return count == 10;
  }
  static bool isQrValid(String qr,) {
    return qr.trim().isNotEmpty;
  }

  static bool hasMinimumImages(int count) {
    return count >= 2;
  }
  static bool isLocationValid(double? lat, double? lng,) {
    return lat != null &&
        lng != null;
  }
}