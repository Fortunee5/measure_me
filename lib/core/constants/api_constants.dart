class ApiConstants {
  static const String baseUrl = 'https://api-dev.measureme.classicalaitem.com';
  
  // Auth
  static const String login = '/api/v1/Auth/login';
  static const String register = '/api/v1/User/create-user';
  static const String verifyUser = '/api/v1/Auth/verify-user';
  static const String resendOtp = '/api/v1/Auth/resend-otp';
  static const String forgetPassword = '/api/v1/Auth/forget-password';
  static const String resetPassword = '/api/v1/Auth/reset-password';
  
  // Measurement Gig
  static const String measurement = '/api/v1/Measurement'; 
  static const String measurementRequests = '/api/v1/MeasurementRequestApplication';
  
  // Submissions
  static const String submissions = '/api/v1/MeasurementSubmission';
  
  // Users
  static const String users = '/api/v1/User';
}