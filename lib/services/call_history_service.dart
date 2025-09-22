import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/call_history.dart';

class CallHistoryService {
  static const String storageKey = "call_history";

  static Future<List<CallHistory>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(storageKey);
    if (data != null) {
      List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => CallHistory.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> saveHistory(List<CallHistory> history) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(storageKey, jsonEncode(history.map((h) => h.toJson()).toList()));
  }
}
