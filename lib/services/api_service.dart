import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_session.dart'; // ADD THIS IMPORT

class ApiService {
  // Vercel backend URL
  static const String baseUrl = 'https://new-articles-backend.vercel.app';

  // GET all articles
  static Future<List<Map<String, dynamic>>> getArticles() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/articles'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load articles: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching articles: $e');
      rethrow;
    }
  }

  // GET bookmarks with article IDs
  static Future<List<int>> getBookmarkedArticleIds() async {
    try {
      //  Use current user's ID instead of hardcoded 1
      final userId = UserSession.getCurrentUserId();

      final response = await http.get(
        Uri.parse('$baseUrl/bookmarks?user_id=$userId'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        // Extract just the article_ids
        return data
            .map<int>((bookmark) => bookmark['article_id'] as int)
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching bookmark IDs: $e');
      return [];
    }
  }

  // GET full bookmarks (for bookmarks screen)
  static Future<List<Map<String, dynamic>>> getBookmarks() async {
    try {
      final userId = UserSession.getCurrentUserId();

      final response = await http.get(
        Uri.parse('$baseUrl/bookmarks?user_id=$userId'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load bookmarks');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }

  // ADD bookmark
  static Future<Map<String, dynamic>?> addBookmark(int articleId) async {
    try {
      final userId = UserSession.getCurrentUserId();

      final response = await http.post(
        Uri.parse('$baseUrl/bookmarks'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId, 'article_id': articleId}),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        print(
          'Failed to add bookmark: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Error adding bookmark: $e');
      return null;
    }
  }

  // FIND bookmark ID by article ID
  static Future<int?> findBookmarkId(int articleId) async {
    try {
      final bookmarks = await getBookmarks();
      for (var bookmark in bookmarks) {
        if (bookmark['article_id'] == articleId) {
          return bookmark['id'];
        }
      }
      return null;
    } catch (e) {
      print('Error finding bookmark: $e');
      return null;
    }
  }

  // DELETE bookmark by article ID
  static Future<bool> deleteBookmarkByArticleId(int articleId) async {
    try {
      // First find the bookmark ID
      final bookmarkId = await findBookmarkId(articleId);
      if (bookmarkId == null) {
        print('Bookmark not found for article $articleId');
        return false;
      }

      // Then delete it
      final response = await http.delete(
        Uri.parse('$baseUrl/bookmarks/$bookmarkId'),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting bookmark: $e');
      return false;
    }
  }
}
