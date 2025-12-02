// Simple user session management
class UserSession {
  static int? _currentUserId;
  static String? _currentUsername;

  // Set user after login
  static void login(int userId, String username) {
    _currentUserId = userId;
    _currentUsername = username;
    print('✅ User logged in: $username (ID: $userId)');
  }

  // Clear user on logout
  static void logout() {
    print('👋 User logged out: $_currentUsername');
    _currentUserId = null;
    _currentUsername = null;
  }

  // Get current user ID (for bookmarks)
  static int getCurrentUserId() {
    return _currentUserId ?? 1; // Default to user 1
  }

  // Get current username
  static String? getCurrentUsername() {
    return _currentUsername;
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return _currentUserId != null;
  }
}
