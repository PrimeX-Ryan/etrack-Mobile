class ApiConstants {
  // Use 10.0.2.2 for Android Emulator to access localhost of the host machine.
  // If running on a real device, use your machine's local IP address (e.g., 192.168.x.x).
  static const String baseUrl = 'https://etrackfac-api.onrender.com';
  static const String loginEndpoint = '/api/login';
  static const String userEndpoint = '/api/user';
  static const String csrfEndpoint = '/sanctum/csrf-cookie';
}
