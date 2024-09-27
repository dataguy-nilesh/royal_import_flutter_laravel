import 'dart:convert';

import 'package:app/models/resturant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/enums.dart';
import '../models/user.dart' as u;
import '../models/login.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  static EmpType selectedEmpType = EmpType.admin;
  static u.User? user;
  static LoginModel? loginModel;
  static String userId = "";
  static RestaurantData? restaurantData;
  static String token = 'token';

  final String _user = "savedUser";

  factory SessionManager() {
    return _instance;
  }

  SessionManager._internal();

  static SessionManager get instance => _instance;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    loginModel = (prefs.getString(_user)?.isNotEmpty ?? false)
        ? LoginModel.fromJson(jsonDecode(prefs.getString(_user)!))
        : null;

    userId = loginModel?.data?.id.toString() ?? "";
    selectedEmpType = user?.type ?? EmpType.importer;
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isRemember = await getRemmberUser();
      await prefs.clear();
      await setRemmberUser(isRemember);

      await saveUser(null);
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  Future<void> saveUser(LoginModel? u) async {
    if (u != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_user, jsonEncode(u.toJson()));
      loginModel = u;
      userId = u.data?.id.toString() ?? '';
    } else {
      loginModel = null;
      final prefs = await SharedPreferences.getInstance();
      final rem = await getRemmberUser();
      prefs.clear();
      setRemmberUser(rem);
    }
  }

  Future<LoginModel> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return LoginModel.fromJson(jsonDecode(prefs.getString(_user)!));
  }

  Future setRemmberUser(Map<String, dynamic> value) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString("remmberuser", jsonEncode(value));
  }

  Future<Map<String, dynamic>> getRemmberUser() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return jsonDecode(pref.getString("remmberuser") ?? "{}");
  }

  Future setNotificationToken(String id) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString("notification", id);
  }

  Future<String?> getNotificationToken() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString("notification");
  }

  Future setAPIToken(String tkn) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString(token, tkn);
  }

  Future<String?> getAPIToken() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(token);
  }

  Future setUserId(String id) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString(userId, id);
  }

  Future<String?> getUserId() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(userId);
  }
}

// extension XUser on u.User {
//   Future<RestaurantData?> getRes() async {
//     //
//     final data = (await FirebaseFirestore.instance
//             .collection('restaurants')
//             .doc(uid)
//             .get())
//         .data();
//     //
//     return (data != null) ? RestaurantData.fromJson(data) : null;
//   }
// }
