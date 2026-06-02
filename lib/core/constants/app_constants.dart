/// App-wide string constants and Hive box names.
class AppConstants {
  AppConstants._();

  // ── App Info ─────────────────────────────────────────────
  static const String appName = 'Heaven Memorial';
  static const String appVersion = '1.0.0';

  // ── Hive Boxes ───────────────────────────────────────────
  static const String journalBox = 'journal_box';
  static const String taskBox = 'task_box';
  static const String settingsBox = 'settings_box';
  static const String moodBox = 'mood_box';

  // ── Secure Storage Keys ──────────────────────────────────
  static const String encryptionKeySecret = 'heaven_memorial_enc_key';
  static const String userPrefsKey = 'user_prefs';

  // ── Pagination ───────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int journalPageSize = 15;

  // ── RevenueCat ───────────────────────────────────────────
  static const String rcPremiumEntitlement = 'premium';
  static const String rcMonthlyProductId = 'tenang_monthly';
  static const String rcYearlyProductId = 'tenang_yearly';

  // ── Storage Buckets ──────────────────────────────────────
  static const String documentsBucket = 'documents';
  static const String journalImagesBucket = 'journal-images';
  static const String audioFilesBucket = 'audio-files';
  static const String avatarsBucket = 'avatars';

  // ── Timeouts ─────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ── Mood ─────────────────────────────────────────────────
  static const List<String> moodLabels = [
    'Very Bad',
    'Bad',
    'Neutral',
    'Good',
    'Very Good',
  ];

  static const List<String> moodEmojis = ['😢', '😔', '😐', '🙂', '😊'];

  // ── Loss Types ───────────────────────────────────────────
  static const List<String> lossTypes = [
    'Spouse / Partner',
    'Parent',
    'Child',
    'Sibling',
    'Friend',
    'Pet',
    'Other',
  ];

  // ── Task Categories ──────────────────────────────────────
  static const List<String> taskCategories = [
    'Administrative',
    'Financial',
    'Memorial',
    'Self-care',
    'Family',
    'Other',
  ];

  // ── Document Categories ──────────────────────────────────
  static const List<String> documentCategories = [
    'Will & Testament',
    'Insurance',
    'Bank & Finance',
    'Property',
    'Medical',
    'Identity',
    'Other',
  ];
}
