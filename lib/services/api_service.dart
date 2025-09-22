import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Demo API for AI agent call (Echo response)
  static Future<String> makeCall(String name, String number) async {
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts'); // Demo API
    final response = await http.post(url, body: jsonEncode({
      "name": name,
      "phone": number
    }), headers: {"Content-Type": "application/json"});

    if (response.statusCode == 201) {
      return "Call completed to $name ($number)";
    } else {
      throw Exception('Failed to make call');
    }
  }
}
