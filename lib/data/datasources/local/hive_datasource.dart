import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';

/// Handles all Hive local storage operations.
/// Data is stored as JSON strings for flexibility without type adapters.
class HiveDatasource {
  // ── Journal ──────────────────────────────────────────────

  Future<void> cacheJournals(
      String userId, List<Map<String, dynamic>> journals) async {
    try {
      final box = Hive.box<dynamic>(AppConstants.journalBox);
      await box.put(userId, jsonEncode(journals));
    } catch (e) {
      throw CacheException(message: 'Failed to cache journals: $e');
    }
  }

  List<Map<String, dynamic>> getCachedJournals(String userId) {
    try {
      final box = Hive.box<dynamic>(AppConstants.journalBox);
      final raw = box.get(userId);
      if (raw == null) return [];
      final list = jsonDecode(raw as String) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw CacheException(message: 'Failed to read cached journals: $e');
    }
  }

  // ── Tasks ────────────────────────────────────────────────

  Future<void> cacheTasks(
      String userId, List<Map<String, dynamic>> tasks) async {
    try {
      final box = Hive.box<dynamic>(AppConstants.taskBox);
      await box.put(userId, jsonEncode(tasks));
    } catch (e) {
      throw CacheException(message: 'Failed to cache tasks: $e');
    }
  }

  List<Map<String, dynamic>> getCachedTasks(String userId) {
    try {
      final box = Hive.box<dynamic>(AppConstants.taskBox);
      final raw = box.get(userId);
      if (raw == null) return [];
      final list = jsonDecode(raw as String) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw CacheException(message: 'Failed to read cached tasks: $e');
    }
  }

  // ── Mood ─────────────────────────────────────────────────

  Future<void> cacheMoods(
      String userId, List<Map<String, dynamic>> moods) async {
    try {
      final box = Hive.box<dynamic>(AppConstants.moodBox);
      await box.put(userId, jsonEncode(moods));
    } catch (e) {
      throw CacheException(message: 'Failed to cache moods: $e');
    }
  }

  List<Map<String, dynamic>> getCachedMoods(String userId) {
    try {
      final box = Hive.box<dynamic>(AppConstants.moodBox);
      final raw = box.get(userId);
      if (raw == null) return [];
      final list = jsonDecode(raw as String) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw CacheException(message: 'Failed to read cached moods: $e');
    }
  }

  // ── Settings ─────────────────────────────────────────────

  Future<void> saveSetting(String key, dynamic value) async {
    try {
      final box = Hive.box<dynamic>(AppConstants.settingsBox);
      await box.put(key, value);
    } catch (e) {
      throw CacheException(message: 'Failed to save setting: $e');
    }
  }

  T? getSetting<T>(String key) {
    try {
      final box = Hive.box<dynamic>(AppConstants.settingsBox);
      return box.get(key) as T?;
    } catch (e) {
      debugPrint('[Hive] getSetting error: $e');
      return null;
    }
  }

  Future<void> clearAll() async {
    await Hive.box<dynamic>(AppConstants.journalBox).clear();
    await Hive.box<dynamic>(AppConstants.taskBox).clear();
    await Hive.box<dynamic>(AppConstants.moodBox).clear();
  }
}
