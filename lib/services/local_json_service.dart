import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import '../models/contact.dart';
import '../models/call_history.dart';

class LocalJsonService {
  static Future<File> _getLocalFile(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$filename');
  }

  // Load contacts (still from assets for now)
  static Future<List<Contact>> loadContacts() async {
    final String response = await rootBundle.loadString('assets/data/contacts.json');
    final data = jsonDecode(response) as List;
    return data.map((json) => Contact.fromJson(json)).toList();
  }

  // Load call history from local file (or copy from assets if not exist)
  static Future<List<CallHistory>> loadCallHistory() async {
    final file = await _getLocalFile('call_history.json');

    if (!await file.exists()) {
      // copy from assets if first time
      final String response = await rootBundle.loadString('assets/data/call_history.json');
      await file.writeAsString(response);
    }

    final content = await file.readAsString();
    final data = jsonDecode(content) as List;
    return data.map((json) => CallHistory.fromJson(json)).toList();
  }

  // Save entire call history
  static Future<void> saveCallHistory(List<CallHistory> history) async {
    final file = await _getLocalFile('call_history.json');
    final jsonStr = jsonEncode(history.map((c) => c.toJson()).toList());
    await file.writeAsString(jsonStr);
  }

  // Add new call
  static Future<void> addCall(CallHistory call) async {
    final history = await loadCallHistory();
    history.insert(0, call); // add at top
    await saveCallHistory(history);
  }
}
