class AppConstants {
  AppConstants._();

  static const int scoutAILimeValue = 0xFFCCFF00;

  static const int pureBlackValue = 0xFF000000;
  static const int deepBlackValue = 0xFF0A0A0A;
  static const int surfaceDarkValue = 0xFF1A1A1A;
  static const int cardDarkValue = 0xFF252525;

  static const int textWhiteValue = 0xFFFFFFFF;
  static const int textGreyValue = 0xFFB0B0B0;
  static const int textMutedValue = 0xFF666666;

  static const int successValue = 0xFF4CAF50;
  static const int warningValue = 0xFFFF9800;
  static const int errorValue = 0xFFF44336;
  static const int infoValue = 0xFF2196F3;

  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;

  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;

  /// Icon sizes
  static const double iconXS = 16.0;
  static const double iconSM = 20.0;
  static const double iconMD = 24.0;
  static const double iconLG = 32.0;
  static const double iconXL = 48.0;

  /// Avatar sizes
  static const double avatarSM = 32.0;
  static const double avatarMD = 48.0;
  static const double avatarLG = 64.0;
  static const double avatarXL = 80.0;

  // ============================================================================
  // TYPOGRAPHY
  // ============================================================================

  /// Font sizes
  static const double fontXS = 12.0;
  static const double fontSM = 14.0;
  static const double fontMD = 16.0;
  static const double fontLG = 18.0;
  static const double fontXL = 20.0;
  static const double fontXXL = 24.0;
  static const double fontXXXL = 32.0;

  /// Font weights
  static const int fontWeightLight = 300;
  static const int fontWeightRegular = 400;
  static const int fontWeightMedium = 500;
  static const int fontWeightSemiBold = 600;
  static const int fontWeightBold = 700;

  // ============================================================================
  // ANIMATION DURATIONS
  // ============================================================================

  static const int animationFast = 150; // milliseconds
  static const int animationNormal = 300;
  static const int animationSlow = 500;

  // ============================================================================
  // LAYOUTS
  // ============================================================================

  /// Max content width for responsive layouts
  static const double maxContentWidth = 600.0;

  /// Bottom navigation bar height
  static const double bottomNavHeight = 60.0;

  /// AppBar height
  static const double appBarHeight = 56.0;

  // ============================================================================
  // STRINGS (Common)
  // ============================================================================

  static const String appName = 'ScoutAI';
  static const String appTagline = 'Reshaping the Future of Sports';

  // Error messages
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection';
  static const String errorTimeout = 'Request timed out';

  // Success messages
  static const String successSaved = 'Saved successfully!';
  static const String successUpdated = 'Updated successfully!';
  static const String successDeleted = 'Deleted successfully!';

  // ============================================================================
  // FEATURES FLAGS (Optional - for toggles)
  // ============================================================================

  static const bool enableNotifications = true;
  static const bool enableMessages = true;
  static const bool enableAnalytics = false; // Set to false for development

  // ============================================================================
  // IMAGE CONSTRAINTS
  // ============================================================================

  /// Profile image settings
  static const int profileImageMaxWidth = 512;
  static const int profileImageMaxHeight = 512;
  static const int profileImageQuality = 85;

  /// Cover image settings
  static const int coverImageMaxWidth = 1024;
  static const int coverImageMaxHeight = 512;
  static const int coverImageQuality = 85;

  /// Post image settings
  static const int postImageMaxWidth = 1080;
  static const int postImageMaxHeight = 1920;
  static const int postImageQuality = 90;

  // ============================================================================
  // PAGINATION
  // ============================================================================

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // ============================================================================
  // VALIDATION
  // ============================================================================

  static const int minPasswordLength = 6;
  static const int maxBioLength = 200;
  static const int maxNameLength = 50;
  static const int maxPostTextLength = 500;

  // ============================================================================
  // REGEX PATTERNS
  // ============================================================================

  static final RegExp emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp phonePattern = RegExp(
    r'^\+?[0-9]{10,15}$',
  );
}
