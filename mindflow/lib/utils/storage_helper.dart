import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/mood_entry.dart';

class StorageHelper {
  static const String _entriesKey = 'mood_entries';
  static const String _onboardingKey = 'completed_onboarding';
  static const String _userNameKey = 'user_name';
  static const String _notificationTimeKey = 'notification_time';
  static const String _themeKey = 'theme_mode';
  
  // Onboarding
  static Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
  
  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }
  
  // User Name
  static Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }
  
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }
  
  // Mood Entries
  static Future<void> saveEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(
      entries.map((e) => e.toJson()).toList(),
    );
    await prefs.setString(_entriesKey, encoded);
  }
  
  static Future<List<MoodEntry>> getEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final String? entriesJson = prefs.getString(_entriesKey);
    
    if (entriesJson == null) return [];
    
    final List<dynamic> decoded = json.decode(entriesJson);
    return decoded.map((e) => MoodEntry.fromJson(e)).toList();
  }
  
  static Future<void> addEntry(MoodEntry entry) async {
    final entries = await getEntries();
    entries.insert(0, entry);
    await saveEntries(entries);
  }
  
  static Future<void> deleteEntry(String id) async {
    final entries = await getEntries();
    entries.removeWhere((entry) => entry.id == id);
    await saveEntries(entries);
  }
  
  static Future<void> updateEntry(MoodEntry entry) async {
    final entries = await getEntries();
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      entries[index] = entry;
      await saveEntries(entries);
    }
  }
  
  // Statistics Calculation
  static Future<MoodStatistics> calculateStatistics() async {
    final entries = await getEntries();
    
    if (entries.isEmpty) {
      return MoodStatistics(
        averageMood: 0,
        averageEnergy: 0,
        averageSleep: 0,
        totalEntries: 0,
        streak: 0,
        activityFrequency: {},
        activityMoodCorrelation: {},
        dominantEmotion: '',
      );
    }
    
    // Calculate averages
    final avgMood = entries.fold<double>(0, (sum, e) => sum + e.mood) / entries.length;
    final avgEnergy = entries.fold<double>(0, (sum, e) => sum + e.energy) / entries.length;
    final avgSleep = entries.fold<double>(0, (sum, e) => sum + e.sleep) / entries.length;
    
    // Calculate streak
    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    for (var entry in entries) {
      final entryDate = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      final checkDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day,
      );
      
      if (entryDate == checkDate) {
        streak++;
        currentDate = currentDate.subtract(Duration(days: 1));
      } else if (entryDate.isBefore(checkDate)) {
        break;
      }
    }
    
    // Activity frequency
    Map<String, int> activityFreq = {};
    for (var entry in entries) {
      for (var activity in entry.activities) {
        activityFreq[activity] = (activityFreq[activity] ?? 0) + 1;
      }
    }
    
    // Activity-mood correlation
    Map<String, List<int>> activityMoods = {};
    for (var entry in entries) {
      for (var activity in entry.activities) {
        activityMoods.putIfAbsent(activity, () => []).add(entry.mood);
      }
    }
    
    Map<String, double> activityCorr = {};
    activityMoods.forEach((activity, moods) {
      activityCorr[activity] = moods.fold<double>(0, (sum, m) => sum + m) / moods.length;
    });
    
    // Dominant emotion
    Map<String, int> emotionFreq = {};
    for (var entry in entries) {
      for (var emotion in entry.emotions) {
        emotionFreq[emotion] = (emotionFreq[emotion] ?? 0) + 1;
      }
    }
    
    String dominantEmotion = '';
    if (emotionFreq.isNotEmpty) {
      dominantEmotion = emotionFreq.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    }
    
    return MoodStatistics(
      averageMood: avgMood,
      averageEnergy: avgEnergy,
      averageSleep: avgSleep,
      totalEntries: entries.length,
      streak: streak,
      activityFrequency: activityFreq,
      activityMoodCorrelation: activityCorr,
      dominantEmotion: dominantEmotion,
    );
  }
  
  // Get entries for date range
  static Future<List<MoodEntry>> getEntriesInRange(DateTime start, DateTime end) async {
    final entries = await getEntries();
    return entries.where((entry) {
      return entry.timestamp.isAfter(start) && entry.timestamp.isBefore(end);
    }).toList();
  }
  
  // Get today's entry
  static Future<MoodEntry?> getTodayEntry() async {
    final entries = await getEntries();
    final today = DateTime.now();
    
    for (var entry in entries) {
      if (entry.timestamp.year == today.year &&
          entry.timestamp.month == today.month &&
          entry.timestamp.day == today.day) {
        return entry;
      }
    }
    
    return null;
  }
  
  // Clear all data
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_entriesKey);
  }
  
  // Export data as JSON string
  static Future<String> exportData() async {
    final entries = await getEntries();
    return json.encode(entries.map((e) => e.toJson()).toList());
  }
}