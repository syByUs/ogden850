import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import '../domain/progress_state.dart';
import '../domain/srs_entry.dart';

/// SharedPreferences 存储键常量
class _Keys {
  static const String favorites = 'favorites';
  static const String progress = 'progress';
  static const String srsData = 'srs_data';
  static const String settings = 'settings';
}

/// 本地存储数据源
///
/// 使用 SharedPreferences 持久化存储用户数据：
/// - 收藏集合（JSON 编码 `List<String>`）
/// - 学习进度（JSON 编码 `ProgressState`）
/// - SRS 数据（JSON 编码 `Map<String, SRSEntry>`）
/// - 应用设置（JSON 编码 `AppSettings`）
///
/// 所有读取操作在数据不存在时返回默认值。
/// 所有写入操作在失败时静默处理，不抛出异常。
class LocalStorageDataSource {
  // ─── 收藏集合 ───────────────────────────────────────────────────────────────

  /// 读取收藏单词集合
  ///
  /// 数据不存在时返回空集合。
  Future<Set<String>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_Keys.favorites);
      if (jsonString == null) return {};
      final list = json.decode(jsonString) as List<dynamic>;
      return list.cast<String>().toSet();
    } catch (_) {
      return {};
    }
  }

  /// 保存收藏单词集合
  ///
  /// 失败时静默处理，不抛出异常。
  Future<void> saveFavorites(Set<String> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(favorites.toList());
      await prefs.setString(_Keys.favorites, jsonString);
    } catch (_) {
      // 静默处理写入失败
    }
  }

  // ─── 学习进度 ───────────────────────────────────────────────────────────────

  /// 读取学习进度状态
  ///
  /// 数据不存在时返回初始默认状态。
  Future<ProgressState> getProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_Keys.progress);
      if (jsonString == null) return ProgressState.initial();
      final map = json.decode(jsonString) as Map<String, dynamic>;
      return ProgressState.fromJson(map);
    } catch (_) {
      return ProgressState.initial();
    }
  }

  /// 保存学习进度状态
  ///
  /// 失败时静默处理，不抛出异常。
  Future<void> saveProgress(ProgressState progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(progress.toJson());
      await prefs.setString(_Keys.progress, jsonString);
    } catch (_) {
      // 静默处理写入失败
    }
  }

  // ─── SRS 数据 ────────────────────────────────────────────────────────────────

  /// 读取所有单词的 SRS 数据
  ///
  /// 数据不存在或解析失败时返回空 Map。
  Future<Map<String, SRSEntry>> getSRSData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_Keys.srsData);
      if (jsonString == null) return {};
      final map = json.decode(jsonString) as Map<String, dynamic>;
      return map.map(
        (key, value) =>
            MapEntry(key, SRSEntry.fromJson(value as Map<String, dynamic>)),
      );
    } catch (_) {
      return {};
    }
  }

  /// 保存所有单词的 SRS 数据
  ///
  /// 失败时静默处理，不抛出异常。
  Future<void> saveSRSData(Map<String, SRSEntry> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = data.map((key, value) => MapEntry(key, value.toJson()));
      final jsonString = json.encode(map);
      await prefs.setString(_Keys.srsData, jsonString);
    } catch (_) {
      // 静默处理写入失败
    }
  }

  // ─── 应用设置 ───────────────────────────────────────────────────────────────

  /// 读取应用设置
  ///
  /// 数据不存在时返回默认设置。
  Future<AppSettings> getSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_Keys.settings);
      if (jsonString == null) return const AppSettings();
      final map = json.decode(jsonString) as Map<String, dynamic>;
      return AppSettings.fromJson(map);
    } catch (_) {
      return const AppSettings();
    }
  }

  /// 保存应用设置
  ///
  /// 失败时静默处理，不抛出异常。
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(settings.toJson());
      await prefs.setString(_Keys.settings, jsonString);
    } catch (_) {
      // 静默处理写入失败
    }
  }
}
