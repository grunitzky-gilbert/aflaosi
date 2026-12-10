import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';

class BlogPost {
  final String id;
  final String title;
  final String snippet;
  final String imageUrl;
  final String videoUrl;
  final String author;
  final DateTime date;
  final bool isPublished;


  BlogPost({
    required this.id,
    required this.title,
    required this.snippet,
    required this.imageUrl,
    required this.videoUrl,
    required this.author,
    required this.date,
    required this.isPublished,
  });

  factory BlogPost.fromMap(Map<String, dynamic> map) {
    return BlogPost(
      id: map['id'],
      title: map['title'] ?? '',
      snippet: map['snippet'],
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      author: map['author'],
      date:map['date'],
      isPublished: map['isPublished']
    );
  }

}
