import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing dynamic duration options
class DurationService {
  static const String _durationsKey = 'duration_options';
  
  /// Default durations that come with the app
  static const List<int> _defaultDurations = [15, 30, 90];
  
  /// Get all duration options
  static Future<List<int>> getDurations() async {
    final prefs = await SharedPreferences.getInstance();
    final durationsString = prefs.getStringList(_durationsKey);
    
    if (durationsString == null || durationsString.isEmpty) {
      return List.from(_defaultDurations);
    }
    
    return durationsString.map((e) => int.parse(e)).toList()..sort();
  }
  
  /// Save duration options
  static Future<void> saveDurations(List<int> durations) async {
    final prefs = await SharedPreferences.getInstance();
    final durationsString = durations.map((e) => e.toString()).toList();
    await prefs.setStringList(_durationsKey, durationsString);
  }
  
  /// Add a new duration option
  static Future<void> addDuration(int days) async {
    final currentDurations = await getDurations();
    if (!currentDurations.contains(days)) {
      currentDurations.add(days);
      currentDurations.sort();
      await saveDurations(currentDurations);
    }
  }
  
  /// Remove a duration option (but keep at least one)
  static Future<bool> removeDuration(int days) async {
    final currentDurations = await getDurations();
    if (currentDurations.length <= 1) {
      return false; // Don't remove if it's the last one
    }
    
    currentDurations.remove(days);
    await saveDurations(currentDurations);
    return true;
  }
  
  /// Reset to default durations
  static Future<void> resetToDefault() async {
    await saveDurations(List.from(_defaultDurations));
  }
}