import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  /// Fetches a list of posts from the API.
  /// Throws an [Exception] if the call fails or server returns error status.
  Future<List<PostModel>> fetchPosts() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        // Parse the body as a list of dynamic maps
        final List<dynamic> data = json.decode(response.body) as List<dynamic>;
        
        // Convert dynamic maps to a strongly typed list of PostModel
        return data.map((item) => PostModel.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load posts. Error code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('An error occurred while fetching posts: $e');
    }
  }
}
