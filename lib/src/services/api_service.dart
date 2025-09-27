import 'package:http/http.dart' as http;
import 'package:civic_sathi/src/config/constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final _storage = const FlutterSecureStorage();

  // Helper method to get headers, automatically including the auth token if it exists.
  Future<Map<String, String>> _getHeaders({bool isMultipart = false}) async {
    final token = await _storage.read(key: 'auth_token');
    final Map<String, String> headers = {};

    // Don't set Content-Type for multipart requests; the http package does it.
    if (!isMultipart) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  // Method for handling login, which uses a form-urlencoded body.
  Future<http.Response> login(String username, String password) async {
    final url = Uri.parse('$API_BASE_URL/token');
    
    // The body for this specific request is a Map, not a JSON string.
    final body = {
      'username': username,
      'password': password,
    };
    
    // The http package automatically sets the correct 'Content-Type' header.
    return await http.post(url, body: body);
  }

  // Generic POST request for sending JSON data (like registration).
  Future<http.Response> post(String endpoint, String body) async {
    final url = Uri.parse('$API_BASE_URL/$endpoint');
    final headers = await _getHeaders();
    return await http.post(url, headers: headers, body: body);
  }
  // --- ADD THIS NEW GET METHOD ---
  Future<http.Response> get(String endpoint) async {
    final url = Uri.parse('$API_BASE_URL/$endpoint');
    final headers = await _getHeaders();
    return await http.get(url, headers: headers);
  }
  // Special POST request for multipart file uploads (photo and audio).
  Future<http.StreamedResponse> multipartPost(
    String endpoint, 
    Map<String, String> body, 
    String photoFilePath,
    String audioFilePath,
  ) async {
      final url = Uri.parse('$API_BASE_URL/$endpoint');
      final headers = await _getHeaders(isMultipart: true);

      final request = http.MultipartRequest('POST', url);
      request.headers.addAll(headers);
      request.fields.addAll(body);
      
      request.files.add(
        await http.MultipartFile.fromPath('photo', photoFilePath)
      );
      request.files.add(
        await http.MultipartFile.fromPath('audio', audioFilePath)
      );

      return await request.send();
  }
}
