/// Supabase table names and column identifiers.
/// Centralised to prevent typos and ease schema changes.
class SupabaseConstants {
  SupabaseConstants._();

  // ── Table Names ──────────────────────────────────────────
  static const String profilesTable = 'profiles';
  static const String journalsTable = 'journals';
  static const String moodsTable = 'moods';
  static const String tasksTable = 'tasks';
  static const String documentsTable = 'documents';
  static const String audiosTable = 'audios';

  // ── Common Columns ───────────────────────────────────────
  static const String colId = 'id';
  static const String colUserId = 'user_id';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  // ── Profile Columns ──────────────────────────────────────
  static const String colEmail = 'email';
  static const String colFullName = 'full_name';
  static const String colAvatarUrl = 'avatar_url';
  static const String colLossType = 'loss_type';
  static const String colDaysSinceLoss = 'days_since_loss';
  static const String colIsPremium = 'is_premium';
  static const String colOnboardingCompleted = 'onboarding_completed';

  // ── Journal Columns ───────────────────────────────────────
  static const String colContent = 'content';
  static const String colMoodScore = 'mood_score';
  static const String colTags = 'tags';
  static const String colImageUrls = 'image_urls';
  static const String colAudioUrl = 'audio_url';

  // ── Mood Columns ─────────────────────────────────────────
  static const String colNote = 'note';
  static const String colRecordedAt = 'recorded_at';

  // ── Task Columns ─────────────────────────────────────────
  static const String colTitle = 'title';
  static const String colCategory = 'category';
  static const String colPriority = 'priority';
  static const String colIsCompleted = 'is_completed';
  static const String colDueDate = 'due_date';

  // ── Document Columns ─────────────────────────────────────
  static const String colFileName = 'file_name';
  static const String colFilePath = 'file_path';
  static const String colFileSize = 'file_size';
  static const String colMimeType = 'mime_type';
  static const String colIsEncrypted = 'is_encrypted';

  // ── Audio Columns ─────────────────────────────────────────
  static const String colDescription = 'description';
  static const String colDurationSeconds = 'duration_seconds';
  static const String colCoverUrl = 'cover_url';
  static const String colOrderIndex = 'order_index';

  // ── Realtime Channels ─────────────────────────────────────
  static const String tasksChannel = 'tasks_changes';
  static const String profilesChannel = 'profiles_changes';
}
