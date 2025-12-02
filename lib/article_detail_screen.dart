import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'mock_data.dart';
import 'services/api_service.dart';
import 'services/user_session.dart';
import 'login_screen.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();
    if (UserSession.isLoggedIn()) {
      isBookmarked = isArticleBookmarked(widget.article.id);
    }
  }

  Future<void> toggleBookmark() async {
    if (!UserSession.isLoggedIn()) {
      _showLoginPrompt();
      return;
    }

    final wasBookmarked = isBookmarked;

    setState(() {
      isBookmarked = !isBookmarked;
      if (isBookmarked) {
        bookmarkedArticleIds.add(widget.article.id);
      } else {
        bookmarkedArticleIds.remove(widget.article.id);
      }
    });

    try {
      if (wasBookmarked) {
        final success = await ApiService.deleteBookmarkByArticleId(
          widget.article.id,
        );
        if (!success) {
          setState(() {
            isBookmarked = true;
            bookmarkedArticleIds.add(widget.article.id);
          });
        }
      } else {
        final result = await ApiService.addBookmark(widget.article.id);
        if (result == null) {
          setState(() {
            isBookmarked = false;
            bookmarkedArticleIds.remove(widget.article.id);
          });
        }
      }
    } catch (e) {
      setState(() {
        isBookmarked = wasBookmarked;
        if (wasBookmarked) {
          bookmarkedArticleIds.add(widget.article.id);
        } else {
          bookmarkedArticleIds.remove(widget.article.id);
        }
      });
    }
  }

  void _showLoginPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.bookmark_border, color: Color(0xFF6B7280)), // ✅ Neutral
            SizedBox(width: 8),
            Text('Login Required'),
          ],
        ),
        content: Text(
          'Please login to bookmark articles!',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      LoginScreen(onThemeToggle: () {}, isDarkMode: false),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF111827)),
            child: Text('Login', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void shareArticle() {
    final shareText =
        '''
📰 ${widget.article.title}

📁 Category: ${widget.article.category}
📅 Date: ${widget.article.date}

${widget.article.content}

---
Shared from News Articles App
    ''';

    Clipboard.setData(ClipboardData(text: shareText));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Article copied to clipboard!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.article.title,
          style: TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Color(0xFF111827),
        actions: [
          IconButton(
            icon: Icon(Icons.share), // Share button
            tooltip: 'Share article',
            onPressed: shareArticle,
          ),
          if (UserSession.isLoggedIn())
            IconButton(
              icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
              tooltip: isBookmarked ? 'Remove bookmark' : 'Add bookmark',
              onPressed: toggleBookmark,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.article.imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image, size: 50),
                  );
                },
              ),
            ),
            SizedBox(height: 16),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getCategoryColor(widget.article.category),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.article.category,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 8),

            Text(
              widget.article.date,
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),

            SizedBox(height: 16),

            Text(
              widget.article.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF111827),
              ),
            ),

            SizedBox(height: 16),

            Text(
              widget.article.content,
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: isDark ? Color(0xFF9CA3AF) : Color(0xFF374151),
              ),
            ),
          ],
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
