import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/network/network_info.dart';
import '../data/datasources/local/hive_datasource.dart';
import '../data/datasources/local/secure_storage_datasource.dart';
import '../data/datasources/remote/supabase_audio_datasource.dart';
import '../data/datasources/remote/supabase_auth_datasource.dart';
import '../data/datasources/remote/supabase_document_datasource.dart';
import '../data/datasources/remote/supabase_journal_datasource.dart';
import '../data/datasources/remote/supabase_mood_datasource.dart';
import '../data/datasources/remote/supabase_task_datasource.dart';
import '../data/repositories/audio_repository_impl.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/document_repository_impl.dart';
import '../data/repositories/journal_repository_impl.dart';
import '../data/repositories/mood_repository_impl.dart';
import '../data/repositories/task_repository_impl.dart';
import '../domain/repositories/audio_repository.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/document_repository.dart';
import '../domain/repositories/journal_repository.dart';
import '../domain/repositories/mood_repository.dart';
import '../domain/repositories/task_repository.dart';
import '../domain/usecases/auth/get_current_user_usecase.dart';
import '../domain/usecases/auth/sign_in_usecase.dart';
import '../domain/usecases/auth/sign_out_usecase.dart';
import '../domain/usecases/auth/sign_up_usecase.dart';
import '../domain/usecases/document/get_documents_usecase.dart';
import '../domain/usecases/document/upload_document_usecase.dart';
import '../domain/usecases/journal/create_journal_usecase.dart';
import '../domain/usecases/journal/delete_journal_usecase.dart';
import '../domain/usecases/journal/get_journals_usecase.dart';
import '../domain/usecases/mood/get_mood_history_usecase.dart';
import '../domain/usecases/mood/save_mood_usecase.dart';
import '../domain/usecases/subscription/check_premium_usecase.dart';
import '../domain/usecases/subscription/get_offerings_usecase.dart';
import '../domain/usecases/task/create_task_usecase.dart';
import '../domain/usecases/task/get_tasks_usecase.dart';
import '../domain/usecases/task/update_task_usecase.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // ── External ─────────────────────────────────────────────

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );

  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  sl.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // ── Core ─────────────────────────────────────────────────

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  // ── Local DataSources ─────────────────────────────────────

  sl.registerLazySingleton<HiveDatasource>(() => HiveDatasource());

  sl.registerLazySingleton<SecureStorageDatasource>(
    () => SecureStorageDatasource(sl<FlutterSecureStorage>()),
  );

  // ── Remote DataSources ────────────────────────────────────

  sl.registerLazySingleton<SupabaseAuthDatasource>(
    () => SupabaseAuthDatasource(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<SupabaseJournalDatasource>(
    () => SupabaseJournalDatasource(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<SupabaseMoodDatasource>(
    () => SupabaseMoodDatasource(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<SupabaseTaskDatasource>(
    () => SupabaseTaskDatasource(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<SupabaseDocumentDatasource>(
    () => SupabaseDocumentDatasource(sl<SupabaseClient>()),
  );

  sl.registerLazySingleton<SupabaseAudioDatasource>(
    () => SupabaseAudioDatasource(sl<SupabaseClient>()),
  );

  // ── Repositories ──────────────────────────────────────────

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authDatasource: sl<SupabaseAuthDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<JournalRepository>(
    () => JournalRepositoryImpl(
      remoteDatasource: sl<SupabaseJournalDatasource>(),
      localDatasource: sl<HiveDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<MoodRepository>(
    () => MoodRepositoryImpl(
      datasource: sl<SupabaseMoodDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(
      remoteDatasource: sl<SupabaseTaskDatasource>(),
      localDatasource: sl<HiveDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<DocumentRepository>(
    () => DocumentRepositoryImpl(
      remoteDatasource: sl<SupabaseDocumentDatasource>(),
      secureStorage: sl<SecureStorageDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<AudioRepository>(
    () => AudioRepositoryImpl(
      datasource: sl<SupabaseAudioDatasource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ── Use Cases ─────────────────────────────────────────────

  // Auth
  sl.registerLazySingleton(() => SignInUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignUpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignOutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(
      () => GetCurrentUserUseCase(sl<AuthRepository>()));

  // Journal
  sl.registerLazySingleton(
      () => CreateJournalUseCase(sl<JournalRepository>()));
  sl.registerLazySingleton(
      () => GetJournalsUseCase(sl<JournalRepository>()));
  sl.registerLazySingleton(
      () => DeleteJournalUseCase(sl<JournalRepository>()));

  // Mood
  sl.registerLazySingleton(() => SaveMoodUseCase(sl<MoodRepository>()));
  sl.registerLazySingleton(
      () => GetMoodHistoryUseCase(sl<MoodRepository>()));

  // Task
  sl.registerLazySingleton(
      () => CreateTaskUseCase(sl<TaskRepository>()));
  sl.registerLazySingleton(() => GetTasksUseCase(sl<TaskRepository>()));
  sl.registerLazySingleton(
      () => UpdateTaskUseCase(sl<TaskRepository>()));

  // Document
  sl.registerLazySingleton(
      () => UploadDocumentUseCase(sl<DocumentRepository>()));
  sl.registerLazySingleton(
      () => GetDocumentsUseCase(sl<DocumentRepository>()));

  // Subscription
  sl.registerLazySingleton(() => CheckPremiumUseCase());
  sl.registerLazySingleton(() => GetOfferingsUseCase());
}
