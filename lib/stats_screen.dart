import 'package:flutter/material.dart';
import 'mock_data.dart';

class StatsScreen extends StatelessWidget {
  final List<Article> articles;

  const StatsScreen({super.key, required this.articles});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate statistics
    Map<String, int> categoryCount = {};
    Map<String, int> categoryWords = {};
    int totalArticles = articles.length;
    int totalWords = 0;

    for (var article in articles) {
      categoryCount[article.category] =
          (categoryCount[article.category] ?? 0) + 1;

      int words = article.content.split(' ').length;
      categoryWords[article.category] =
          (categoryWords[article.category] ?? 0) + words;
      totalWords += words;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics Dashboard'),
        backgroundColor: Color(0xFF111827),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall Stats Card
            Card(
              color: isDark ? Color(0xFF1E293B) : Color(0xFFF3F4F6),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.analytics,
                          color: Color(0xFF6B7280),
                          size: 28,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Overall Statistics',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 24),
                    _buildStatRow(
                      'Total Articles',
                      '$totalArticles',
                      Icons.article,
                      isDark,
                    ),
                    _buildStatRow(
                      'Total Words',
                      '${totalWords.toString()}',
                      Icons.text_fields,
                      isDark,
                    ),
                    _buildStatRow(
                      'Avg Words/Article',
                      '${(totalWords / totalArticles).round()}',
                      Icons.calculate,
                      isDark,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Articles by Category',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 12),

            // Category cards
            ...categoryCount.entries.map((entry) {
              String category = entry.key;
              int count = entry.value;
              int words = categoryWords[category] ?? 0;
              double percentage = (count / totalArticles) * 100;

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _getCategoryColor(category),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getCategoryIcon(category),
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : Color(0xFF111827),
                                  ),
                                ),
                                Text(
                                  '$count articles (${percentage.toStringAsFixed(1)}%)',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(
                                category,
                              ).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _getCategoryColor(category),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: isDark
                              ? Color(0xFF374151)
                              : Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getCategoryColor(category),
                          ),
                          minHeight: 8,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$words total words',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          Text(
                            '${(words / count).round()} avg/article',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Color(0xFF6B7280)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Color(0xFF9CA3AF) : Color(0xFF374151),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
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

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Tech':
        return Icons.computer;
      case 'Business':
        return Icons.business_center;
      case 'Sports':
        return Icons.sports_soccer;
      case 'Health':
        return Icons.favorite;
      default:
        return Icons.article;
    }
  }
}
