import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/contact.dart';

class ContactService {
  static const String storageKey = "contacts";

  static Future<List<Contact>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(storageKey);
    if (data != null) {
      List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => Contact.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> saveContacts(List<Contact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(storageKey, jsonEncode(contacts.map((c) => c.toJson()).toList()));
  }
}
