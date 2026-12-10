import 'dart:convert';
import 'package:http/http.dart' as http;

class RuangService {
  static const chat = String.fromEnvironment('CHAT_API_URL', defaultValue: 'http://localhost:3000/api/chat');
  static Future<dynamic> request(String path, {Map<String, dynamic>? body, String? token}) async {
    final url = Uri.parse(chat).resolve('/api/ruang/$path');
    final headers = {'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'};
    final response = await (body == null ? http.get(url, headers: headers) : http.post(url, headers: headers, body: jsonEncode(body))).timeout(const Duration(seconds: 12));
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 400) throw Exception(data['error'] ?? 'Server bermasalah');
    return data;
  }
}
