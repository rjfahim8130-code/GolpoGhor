// File: lib/core/constants/app_constants.dart
// ─────────────────────────────────────────────────────

class AppConstants {
  AppConstants._();

  static const String appName = 'গল্পঘর';
  static const String appNameEn = 'GolpoGhor';
  static const String appVersion = '1.0.1';

  /// Public site (GitHub Pages)
  static const String publicBaseUrl =
      'https://rjfahim8130-code.github.io/GolpoGhor';
  static const String privacyPolicyUrl =
      'https://rjfahim8130-code.github.io/GolpoGhor/privacy.html';
  static const String termsOfServiceUrl =
      'https://rjfahim8130-code.github.io/GolpoGhor/terms.html';
  static const String supportRepoUrl =
      'https://github.com/rjfahim8130-code/GolpoGhor';

  // ক্যাটাগরি (UI-তে l10n.categoryList ব্যবহার করুন)
  static const List<String> categoryKeys = [
    'catRomance',
    'catMystery',
    'catHorror',
    'catSocial',
    'catHistory',
    'catComedy',
    'catTeen',
    'catOther',
  ];

  // রিঅ্যাকশন টাইপ
  static const List<String> reactionTypes = [
    'like',
    'love',
    'wow',
    'sad',
    'fire',
  ];

  // পেজিনেশন
  static const int feedPageSize = 15;
  static const int listPageSize = 20;

  // Search
  static const int searchDebounceMs = 300;
  static const int searchRecentMax = 10;

  // Reader
  static const double readerLogoOpacity = 0.10;
  static const double minFontScale = 0.55;
  static const double maxFontScale = 1.50;
  static const double defaultFontScale = 0.95;
  static const double fontScaleStep = 0.08;

  // Notification (in-app)
  static const int notificationRetentionDays = 2;
  static const int notificationPageSize = 30;

  // Comment
  static const int commentMaxLength = 1000;
  static const int reportReasonMaxLength = 500;

  // Upload & network
  static const int maxUploadImageMb = 5;
  static const int maxUploadVideoMb = 50;
  static const int apiTimeoutSeconds = 30;

  // Session cache keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefLocale = 'app_locale';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefProfileSetupDone = 'profile_setup_done';
  static const String prefNotifCleanupLast = 'notif_cleanup_last';
  static const String prefAdminCached = 'is_admin_cached';

  // Notification preference keys
  static const String prefNotifPush = 'notif_push';
  static const String prefNotifLikes = 'notif_likes';
  static const String prefNotifComments = 'notif_comments';
  static const String prefNotifMentions = 'notif_mentions';
  static const String prefNotifFollowers = 'notif_followers';
  static const String prefNotifAuthorUpdates = 'notif_author_updates';
  static const String prefNotifSavedUpdates = 'notif_saved_updates';
}