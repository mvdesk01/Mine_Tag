import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static SessionManager? _instance;

  SessionManager._internal();

  factory SessionManager() {
    _instance ??= SessionManager._internal();
    return _instance!;
  }

  late SharedPreferences _preferences;

  /// Initialize in main()
  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }


  static const String locationIdKey = "location_id";
  static const String locationNameKey = "location_name";
  static const String usernamekey = "user_name";


  Future<void> saveLocation({
    required int locationId,
    required String locationName,
  }) async {
    await _preferences.setInt(locationIdKey, locationId);
    await _preferences.setString(locationNameKey, locationName);
  }

  int get locationId {
    return _preferences.getInt(locationIdKey) ?? 0;
  }

  // =========================================
  // Get Location Name
  // =========================================

  String get locationName {
    return _preferences.getString(locationNameKey) ?? "";
  }
  String get userName{
    return _preferences.getString(usernamekey) ?? "";
  }

  // =========================================
  // Check Location Selected
  // =========================================

  bool get hasLocation {
    return _preferences.containsKey(locationIdKey);
  }

  // =========================================
  // Clear Only Location
  // =========================================

  Future<void> clearLocation() async {
    await _preferences.remove(locationIdKey);
    await _preferences.remove(locationNameKey);
  }

  // =========================================
  // Clear Full Session
  // =========================================

  Future<void> clearSession() async {
    await _preferences.clear();
  }


  // ==========================
  // SAVE LOGIN SESSION
  // ==========================

  Future<void> saveLoginSession({
    required String username,
    required String password,
  }) async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString("username", username);

    await prefs.setString("password", password);

    await prefs.setBool("isLogin", true);
  }

  // ==========================
  // GET USERNAME
  // ==========================

  Future<String?> getUsername() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString("username");
  }

  // ==========================
  // GET PASSWORD
  // ==========================

  Future<String?> getPassword() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString("password");
  }

  // ==========================
  // CHECK LOGIN
  // ==========================

  Future<bool> isLoggedIn() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getBool("isLogin") ?? false;
  }

  // ==========================
  // LOGOUT
  // ==========================

  Future<void> logout() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.clear();
  }
}