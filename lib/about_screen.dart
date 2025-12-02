import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('About'),
        backgroundColor: Color(0xFF111827), //  Neutral dark
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 80,
                color: Color(0xFF6B7280), //  Neutral gray
              ),

              SizedBox(height: 24),

              Text(
                'News Articles Application',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? Colors.white
                      : Color(0xFF111827), //  Theme aware
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 8),

              Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280), // Neutral gray
                ),
              ),

              SizedBox(height: 32),

              Text(
                'Created by:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? Colors.white
                      : Color(0xFF111827), //  Theme aware
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Team: BabySharkDoDo News',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280), //  Neutral gray
                ),
              ),

              SizedBox(height: 12),

              Text(
                'Min Myat Wai Yan Hein (6703138)',
                style: TextStyle(
                  color: isDark
                      ? Color(0xFF9CA3AF)
                      : Color(0xFF374151), //  Theme aware
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Kyaw Naing Lin (6707126)',
                style: TextStyle(
                  color: isDark
                      ? Color(0xFF9CA3AF)
                      : Color(0xFF374151), //  Theme aware
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Zwe Khant (6704803)',
                style: TextStyle(
                  color: isDark
                      ? Color(0xFF9CA3AF)
                      : Color(0xFF374151), // Theme aware
                ),
              ),

              SizedBox(height: 32),

              Text(
                'A full-stack mobile application for browsing and bookmarking news articles.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280), //  Neutral gray
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
