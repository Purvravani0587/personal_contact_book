class AppConstants {
  // Hive box names
  static const String contactsBox = 'contacts_box';
  static const String settingsBox = 'settings_box';

  // SharedPreferences keys
  static const String themeKey = 'is_dark_mode';
  static const String onboardingKey = 'onboarding_done';

  // Contact categories
  static const List<String> categories = [
    'Personal',
    'Work',
    'Family',
    'Friends',
    'Other',
  ];

  // Sort options
  static const List<String> sortOptions = [
    'Name (A-Z)',
    'Name (Z-A)',
    'Recently Added',
    'Category',
  ];

  // App info
  static const String appName = 'ContactBook';
  static const String appVersion = '1.0.0';
}
