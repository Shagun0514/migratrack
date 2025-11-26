class ApiConfig {
  // Base URL - Using 127.0.0.1 instead of localhost for Flutter Web compatibility
  static const String baseUrl = 'http://127.0.0.1:5000/api';
  
  // Platform-specific URLs (for reference):
  // For Android emulator: 'http://10.0.2.2:5000/api'
  // For iOS simulator: 'http://localhost:5000/api'
  // For real device on same WiFi: 'http://YOUR_COMPUTER_IP:5000/api'
  // For Windows/Web/Desktop: 'http://127.0.0.1:5000/api' ← This is what we're using
  
  // Auth endpoints
  static const String signup = '$baseUrl/auth/signup';
  static const String login = '$baseUrl/auth/login';
  static const String getMe = '$baseUrl/auth/me';
  
  // User endpoints
  static const String profile = '$baseUrl/user/profile';
  static const String changePassword = '$baseUrl/user/change-password';
  
  // Attack endpoints
  static const String attacks = '$baseUrl/attacks';
  
  // Lifestyle endpoints
  static const String lifestyle = '$baseUrl/lifestyle';
  static const String lifestyleToday = '$baseUrl/lifestyle/today';
  
  // Analytics endpoints
  static const String monthlyAnalytics = '$baseUrl/analytics/monthly';
  static const String weeklyAnalytics = '$baseUrl/analytics/weekly';
  static const String weatherAdvice = '$baseUrl/analytics/weather-advice';
  static const String triggers = '$baseUrl/analytics/triggers';
}
