import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'article_detail_screen.dart';
import 'bookmarks_screen.dart';
import 'services/api_service.dart';
import 'stats_screen.dart';
import 'services/user_session.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchText = "";
  String selectedCategory = "All";
  List<Article> articles = [];
  bool isLoading = true;
  String? errorMessage;

  // Remember last 5 searches - search history
  List<String> recentSearches = [];
  bool showSearchSuggestions = false;
  final FocusNode searchFocusNode = FocusNode();
  final TextEditingController searchController = TextEditingController();

  // Filter by Tech, Business, Sports, Health - Categories

  final List<String> categories = [
    "All",
    "Tech",
    "Business",
    "Sports",
    "Health",
  ];

  @override
  void initState() {
    super.initState();
    loadArticles();
    if (UserSession.isLoggedIn()) {
      loadBookmarks();
    }
  }

  Future<void> loadArticles() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getArticles();
      setState(() {
        articles = data.map((json) => Article.fromJson(json)).toList();
        isLoading = false;
      });
      print('✅ Loaded ${articles.length} articles from backend');
    } catch (e) {
      print('❌ Error loading articles: $e');
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load articles. Please check your connection.';
      });
    }
  }

  Future<void> loadBookmarks() async {
    if (!UserSession.isLoggedIn()) return;

    try {
      final bookmarkedIds = await ApiService.getBookmarkedArticleIds();
      setState(() {
        bookmarkedArticleIds = bookmarkedIds.toSet();
      });
      print('✅ Loaded ${bookmarkedIds.length} bookmarks');
    } catch (e) {
      print('❌ Error loading bookmarks: $e');
    }
  }

  Future<void> toggleBookmark(int articleId) async {
    if (!UserSession.isLoggedIn()) {
      _showLoginPrompt();
      return;
    }

    final wasBookmarked = isArticleBookmarked(articleId);

    setState(() {
      if (wasBookmarked) {
        bookmarkedArticleIds.remove(articleId);
      } else {
        bookmarkedArticleIds.add(articleId);
      }
    });

    try {
      if (wasBookmarked) {
        final success = await ApiService.deleteBookmarkByArticleId(articleId);
        if (!success) {
          setState(() {
            bookmarkedArticleIds.add(articleId);
          });
          _showMessage('Failed to remove bookmark');
        } else {
          _showMessage('Bookmark removed');
        }
      } else {
        final result = await ApiService.addBookmark(articleId);
        if (result == null) {
          setState(() {
            bookmarkedArticleIds.remove(articleId);
          });
          _showMessage('Failed to add bookmark');
        } else {
          _showMessage('Bookmark added');
        }
      }
    } catch (e) {
      setState(() {
        if (wasBookmarked) {
          bookmarkedArticleIds.add(articleId);
        } else {
          bookmarkedArticleIds.remove(articleId);
        }
      });
      _showMessage('Error: $e');
    }
  }

  void _showLoginPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.bookmark_border, color: Color(0xFF6B7280)),
            SizedBox(width: 8),
            Text('Login Required'),
          ],
        ),
        content: Text(
          'Please login to bookmark articles and save your favorites!',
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
                  builder: (_) => LoginScreen(
                    onThemeToggle: widget.onThemeToggle,
                    isDarkMode: widget.isDarkMode,
                  ),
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter logic( User tap tech. App shows only Tech articles. Taps All. Shows everything.)
    List<Article> filteredArticles = articles.where((a) {
      bool categoryMatch =
          selectedCategory == "All" || a.category == selectedCategory;

      bool searchMatch = a.title.toLowerCase().contains(
        searchText.toLowerCase(),
      );

      return categoryMatch && searchMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              "NewArticles",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${articles.length}',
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
        actions: [
          // Dark mode button
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode', //Dark mode
            onPressed: () {
              widget.onThemeToggle(); // Switches theme
            },
          ),

          IconButton(
            icon: Icon(Icons.bar_chart, color: Colors.white),
            tooltip: 'Statistics',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StatsScreen(articles: articles),
                ),
              );
            },
          ),

          if (UserSession.isLoggedIn())
            IconButton(
              icon: Icon(Icons.bookmark, color: Colors.white),
              tooltip: 'My Bookmarks',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BookmarksScreen()),
                );
                await loadBookmarks();
              },
            ),

          PopupMenuButton<String>(
            icon: Icon(
              UserSession.isLoggedIn() ? Icons.account_circle : Icons.login,
              color: Colors.white,
            ),
            tooltip: UserSession.isLoggedIn()
                ? UserSession.getCurrentUsername()
                : 'Login',
            onSelected: (value) {
              if (value == 'logout') {
                UserSession.logout();
                bookmarkedArticleIds.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LoginScreen(
                      onThemeToggle: widget.onThemeToggle,
                      isDarkMode: widget.isDarkMode,
                    ),
                  ),
                  (route) => false,
                );
              } else if (value == 'login') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LoginScreen(
                      onThemeToggle: widget.onThemeToggle,
                      isDarkMode: widget.isDarkMode,
                    ),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              if (UserSession.isLoggedIn()) ...[
                PopupMenuItem(
                  enabled: false,
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 20, color: Color(0xFF6B7280)),
                      SizedBox(width: 8),
                      Text(
                        UserSession.getCurrentUsername() ?? '',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 20),
                      SizedBox(width: 8),
                      Text('Logout'),
                    ],
                  ),
                ),
              ] else ...[
                PopupMenuItem(
                  value: 'login',
                  child: Row(
                    children: [
                      Icon(Icons.login, size: 20),
                      SizedBox(width: 8),
                      Text('Login'),
                    ],
                  ),
                ),
              ],
            ],
          ),

          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: () {
              loadArticles();
              if (UserSession.isLoggedIn()) {
                loadBookmarks();
              }
            },
          ),
        ],
      ),

      body: GestureDetector(
        onTap: () {
          if (showSearchSuggestions) {
            setState(() => showSearchSuggestions = false);
          }
          FocusScope.of(context).unfocus();
        },
        child: Column(
          children: [
            // SEARCH BAR
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    focusNode: searchFocusNode,
                    decoration: InputDecoration(
                      hintText: "Search articles...",
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: searchText.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  searchController.clear();
                                  searchText = "";
                                  showSearchSuggestions = false;
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    onTap: () {
                      if (recentSearches.isNotEmpty) {
                        setState(() => showSearchSuggestions = true);
                      }
                    },
                    onSubmitted: (value) {
                      if (value.isNotEmpty && !recentSearches.contains(value)) {
                        setState(() {
                          recentSearches.insert(0, value);
                          if (recentSearches.length > 5) {
                            recentSearches.removeLast();
                          }
                          showSearchSuggestions = false;
                        });
                      }
                    },
                  ),

                  // Search suggestions
                  if (showSearchSuggestions && recentSearches.isNotEmpty)
                    Container(
                      margin: EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Recent Searches',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Spacer(),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      recentSearches.clear();
                                      showSearchSuggestions = false;
                                    });
                                  },
                                  child: Text(
                                    'Clear',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1),
                          ...recentSearches
                              .map(
                                (search) => ListTile(
                                  dense: true,
                                  leading: Icon(Icons.search, size: 18),
                                  title: Text(search),
                                  onTap: () {
                                    setState(() {
                                      searchController.text = search;
                                      searchText = search;
                                      showSearchSuggestions = false;
                                    });
                                    searchFocusNode.unfocus();
                                  },
                                ),
                              )
                              .toList(),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 10),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  String cat = categories[i];
                  bool selected = (cat == selectedCategory);

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: Color(0xFF6B7280),
                      backgroundColor: isDark
                          ? Color(0xFF1E293B)
                          : Colors.grey[200],
                      labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : (isDark ? Colors.white : Colors.black),
                      ),
                      onSelected: (value) {
                        setState(() => selectedCategory = cat);
                      },
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 5),

            // ARTICLE LIST
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await loadArticles();
                  if (UserSession.isLoggedIn()) {
                    await loadBookmarks();
                  }
                },
                child: isLoading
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
                              'Loading articles...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      )
                    : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.red[300],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Failed to load articles',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: loadArticles,
                              icon: Icon(Icons.refresh),
                              label: Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF111827),
                              ),
                            ),
                          ],
                        ),
                      )
                    : filteredArticles.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 24),
                            Text(
                              'No Articles Found',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : Color(0xFF111827),
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Cant find the information you are looking for',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            Text(
                              'changing the category filter',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  searchController.clear();
                                  searchText = "";
                                  selectedCategory = "All";
                                });
                              },
                              icon: Icon(Icons.clear_all),
                              label: Text('Clear All Filters'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF111827),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredArticles.length,
                        itemBuilder: (context, index) {
                          final article = filteredArticles[index];
                          return _buildArticleCard(article);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleCard(Article article) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isBookmarked = false;
    if (UserSession.isLoggedIn()) {
      isBookmarked = isArticleBookmarked(article.id);
    }
    // Swipe Gesture
    return Dismissible(
      key: Key('article_${article.id}'),
      direction: UserSession.isLoggedIn()
          ? DismissDirection
                .endToStart // Swipe left
          : DismissDirection.none,
      confirmDismiss: (direction) async {
        if (!UserSession.isLoggedIn()) {
          _showLoginPrompt();
          return false;
        }

        await toggleBookmark(article.id); // Calls API
        return false;
      },
      background: Container(
        // Shows bookmark icon when swiping
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isBookmarked ? Colors.red : Color(0xFF6B7280),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
              color: Colors.white,
              size: 32,
            ),
            SizedBox(height: 4),
            Text(
              isBookmarked ? 'Remove' : 'Bookmark',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: Card(
        // Article card
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ArticleDetailScreen(article: article),
              ),
            );
            if (UserSession.isLoggedIn()) {
              await loadBookmarks();
            }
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
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 180,
                      color: Colors.grey[200],
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey[500],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Image not available',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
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
                        SizedBox(width: 10),
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Color(0xFF6B7280),
                        ),
                        SizedBox(width: 4),
                        Text(
                          _getReadingTime(article.content),
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 12,
                          ),
                        ),
                        Spacer(),
                        if (UserSession.isLoggedIn())
                          InkWell(
                            onTap: () => toggleBookmark(article.id),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: isBookmarked
                                    ? Colors.red
                                    : Color(0xFF9CA3AF),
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
                        color: isDark ? Colors.white : Color(0xFF111827),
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
                        color: isDark ? Color(0xFF9CA3AF) : Color(0xFF374151),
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

  // Reading Time
  String _getReadingTime(String content) {
    int wordCount = content.split(' ').length;
    int minutes = (wordCount / 200).ceil();
    return '$minutes min read';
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

  @override
  void dispose() {
    searchFocusNode.dispose();
    searchController.dispose();
    super.dispose();
  }
}
