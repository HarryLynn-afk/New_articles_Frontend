import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'services/api_service.dart';
import 'article_detail_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<Article> bookmarkedArticles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    setState(() => isLoading = true);

    try {
      final bookmarks = await ApiService.getBookmarks();
      final articleIds = bookmarks.map((b) => b['article_id'] as int).toList();

      final allArticlesData = await ApiService.getArticles();
      final allArticles = allArticlesData
          .map((json) => Article.fromJson(json))
          .toList();

      setState(() {
        bookmarkedArticles = allArticles
            .where((a) => articleIds.contains(a.id))
            .toList();
        isLoading = false;
      });

      print('✅ Loaded ${bookmarkedArticles.length} bookmarked articles');
    } catch (e) {
      print('❌ Error loading bookmarks: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> removeBookmark(int articleId) async {
    setState(() {
      bookmarkedArticles.removeWhere((article) => article.id == articleId);
      bookmarkedArticleIds.remove(articleId);
    });

    try {
      final success = await ApiService.deleteBookmarkByArticleId(articleId);
      if (!success) {
        _showMessage('Failed to remove bookmark');
        await loadBookmarks();
      } else {
        _showMessage('Bookmark removed');
      }
    } catch (e) {
      _showMessage('Error: $e');
      await loadBookmarks();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('My Bookmarks'),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${bookmarkedArticles.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Color(0xFF111827), 
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF6B7280), 
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  Text(
                    'Loading bookmarks...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF), 
                    ),
                  ),
                ],
              ),
            )
          : bookmarkedArticles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No bookmarks yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? Colors.white
                          : Color(0xFF111827), 
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start bookmarking articles to see them here',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF), 
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loadBookmarks,
              child: ListView.builder(
                itemCount: bookmarkedArticles.length,
                itemBuilder: (context, index) {
                  final article = bookmarkedArticles[index];
                  return _buildBookmarkCard(article);
                },
              ),
            ),
    );
  }

  Widget _buildBookmarkCard(Article article) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key('bookmark_${article.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        await removeBookmark(article.id);
        return true;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 32),
            SizedBox(height: 4),
            Text(
              'Remove',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ArticleDetailScreen(article: article),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  article.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: Icon(Icons.broken_image, size: 50),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(article.category),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            article.category,
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          article.date,
                          style: TextStyle(
                            color: Color(0xFF6B7280), 
                            fontSize: 12,
                          ),
                        ),
                        Spacer(),
                        InkWell(
                          onTap: () => removeBookmark(article.id),
                          child: Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.bookmark_remove,
                              color: Colors.red,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      article.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Colors.white
                            : Color(0xFF111827), 
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6),
                    Text(
                      article.content.length > 100
                          ? "${article.content.substring(0, 100)}..."
                          : article.content,
                      style: TextStyle(
                        color: isDark
                            ? Color(0xFF9CA3AF)
                            : Color(0xFF374151), 
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Tech':
        return Colors.blue;
      case 'Business':
        return Colors.orange;
      case 'Sports':
        return Colors.green;
      case 'Health':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
