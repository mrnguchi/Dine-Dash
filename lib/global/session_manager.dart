class SessionManager {
  static int? userId;
  static String? fullName;
  static String? email;
  static String? phone;

  static bool get isLoggedIn => userId != null;
  static String get firstName =>
      (fullName != null && fullName!.trim().isNotEmpty)
          ? fullName!.trim().split(' ').first
          : 'Profile';

  static void setUser(Map<String, dynamic> user) {
    userId = user['id'];
    fullName = user['fullName'];
    email = user['email'];
    phone = user['phone'];
  }
}