class AppConstants {
  // Subscription Plans
  static const String basicPlan = 'basic';
  static const String proPlan = 'pro';
  static const String premiumPlan = 'premium';
  
  static const double basicPlanPrice = 299.0;
  static const double proPlanPrice = 599.0;
  static const double premiumPlanPrice = 999.0;
  
  // Maintenance Status
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';
  
  // Notification
  static const int rentReminderDaysBefore = 3;
  
  // Razorpay Keys (Replace with your actual keys)
  static const String razorpayKey = 'YOUR_RAZORPAY_KEY_ID';
  
  // Collections
  static const String usersCollection = 'users';
  static const String propertiesCollection = 'properties';
  static const String tenantsCollection = 'tenants';
  static const String rentsCollection = 'rents';
  static const String maintenanceCollection = 'maintenance';
}
