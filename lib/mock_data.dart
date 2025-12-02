class Article {
  final int id;
  final String title;
  final String content;
  final String imageUrl;
  final String category;
  final String date;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.category,
    required this.date,
  });

  // Convert JSON from backend to Article object
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['image_url'] ?? '',
      category: json['category'] ?? '',
      date: json['date'] ?? '',
    );
  }
}

// Bookmark model for backend
class Bookmark {
  final int id;
  final int userId;
  final int articleId;
  final String createdAt;

  // Optional: article details if backend returns them
  final Article? article;

  Bookmark({
    required this.id,
    required this.userId,
    required this.articleId,
    required this.createdAt,
    this.article,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'],
      userId: json['user_id'] ?? 1,
      articleId: json['article_id'],
      createdAt: json['created_at'] ?? '',
      article: json['article'] != null
          ? Article.fromJson(json['article'])
          : null,
    );
  }
}

// Global state for bookmarked article IDs (cached from backend)
Set<int> bookmarkedArticleIds = {};

// Check if article is bookmarked
bool isArticleBookmarked(int articleId) {
  return bookmarkedArticleIds.contains(articleId);
}
