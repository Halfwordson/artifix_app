import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_role.dart';
import 'auth_service.dart';

class UserRoleService {
  static const _key = 'user_role';

  static Future<void> setRole(UserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(_key, role.name);
  }

  static Future<UserRole> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);

    final user = AuthService.currentUser;
    final claims = user != null ? (await user.getIdTokenResult(true)).claims : null;
    final roleClaim = claims != null ? claims['role'] as String? : null;
    if (roleClaim == 'admin') return UserRole.admin;
    if (roleClaim == 'handyman') return UserRole.handyman;
    if (roleClaim == 'guest') return UserRole.guest;

    // 👇 Fallback till prefs (t.ex. för guest)
    if (value == 'handyman') return UserRole.handyman;
    if (value == 'guest') return UserRole.guest;

    // 👇 Sätt default som guest om ingen roll finns
    return UserRole.guest;
  }

  static Future<void> clearRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
