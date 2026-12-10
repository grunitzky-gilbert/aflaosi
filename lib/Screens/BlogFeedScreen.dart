import 'package:flutter/material.dart';
import 'package:aflaosi/models/blog_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/Screens/BlogReaderScreen.dart';

// import 'package:share_plus/share_plus.dart'; // Optional for native sharing

class BlogFeedScreen extends StatefulWidget {
  static const String routeName = '/blog';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const BlogFeedScreen(),
    );
  }

  const BlogFeedScreen({super.key});

  @override
  State<BlogFeedScreen> createState() => _BlogFeedScreenState();
}

class _BlogFeedScreenState extends State<BlogFeedScreen> {
  final call_api call = call_api();
  final List<BlogPost> _posts = [];
  
  int _page = 1;
  final int _limit = 5;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchBlogs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Infinite scroll listener matching your pagination setup
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMore) {
        _fetchBlogs();
      }
    }
  }

  Future<void> _fetchBlogs() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      // Pass a dummy or empty authorization if public endpoint, or pass user token if required
      Map<String, dynamic> value = await call.getBlog( _page, _limit);
      
      if (value['message'] == 'Data retrieved') {
        List data = value['data'];
        if (mounted) {
          setState(() {
            for (var element in data.cast<Map<String, dynamic>>()) {
              // Only load published blogs for buyers
              BlogPost post = BlogPost.fromMap(element);
              if (post.isPublished) {
                _posts.add(post);
              }
            }
            
            if (value['pagination'] != null &&
                value['pagination']['totalPages'] <= _page) {
              _hasMore = false;
            } else {
              _page++;
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading public blogs: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Aflaosi Insights & News'),
 
      ),
      body: _posts.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A148C)))
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _posts.clear();
                  _page = 1;
                  _hasMore = true;
                });
                await _fetchBlogs();
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _posts.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _posts.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final post = _posts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BlogReaderScreen(post: post),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (post.imageUrl.isNotEmpty)
                            Image.network(
                              post.imageUrl,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 120,
                                color: Colors.grey[200],
                                child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  post.snippet,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      'By ${post.author}',
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '•  ${post.date.toLocal().toString().split(' ')[0]}',
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      'Read More',
                                      style: TextStyle(
                                        color: Color(0xFF4A148C),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}