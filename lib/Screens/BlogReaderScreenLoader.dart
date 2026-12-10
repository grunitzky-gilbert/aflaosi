import 'package:aflaosi/Screens/BlogReaderScreen.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:aflaosi/models/blog_model.dart';

class BlogReaderScreenLoader extends StatefulWidget {
  final String blogId;

  const BlogReaderScreenLoader({super.key, required this.blogId});

  @override
  State<BlogReaderScreenLoader> createState() => _BlogReaderScreenLoaderState();
}

class _BlogReaderScreenLoaderState extends State<BlogReaderScreenLoader> {
  final call_api call = call_api();
  BlogPost? _post;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchSingleBlog();
  }

  Future<void> _fetchSingleBlog() async {
    try {
      // Fetch blog by ID from your API
      Map<String, dynamic> response = await call.getBlogById(widget.blogId);
      if (response['message'] == 'Data retrieved' && response['data'] != null) {
        setState(() {
          _post = BlogPost.fromMap(response['data']);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Article not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading article';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF4A148C))),
      );
    }

    if (_errorMessage != null || _post == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(_errorMessage ?? 'Article unavailable')),
      );
    }

    return BlogReaderScreen(post: _post!);
  }
}