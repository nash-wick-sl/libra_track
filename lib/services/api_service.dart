
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator uses this address to access the computer's local server.
  static const String baseUrl = 'http://10.0.2.2:3000';

  // GET request: retrieves data from the backend.
  Future<dynamic> getData(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load data: ${response.body}');
    }
  }

  // POST request: sends new data to the backend.
  Future<dynamic> postData(
      String endpoint, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Request failed: ${response.body}');
    }
  }

  // PUT request: updates existing data in the backend.
  Future<dynamic> putData(
      String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Update failed: ${response.body}');
    }
  }

  // DELETE request: removes data from the backend.
  Future<dynamic> deleteData(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Delete failed: ${response.body}');
    }
  }
}
