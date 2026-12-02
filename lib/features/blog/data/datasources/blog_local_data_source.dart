import 'dart:convert';

import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class BlogLocalDataSource {
  Future<void> cacheBlogs(List<BlogModel> blogs);
  List<BlogModel> getCachedBlogs();
  Set<String> getBookmarkedIds();
  Future<Set<String>> toggleBookmark(String blogId);
}

class BlogLocalDataSourceImpl implements BlogLocalDataSource {
  static const _cacheKey = 'cached_blogs';
  static const _bookmarksKey = 'bookmarked_blog_ids';

  final SharedPreferences prefs;
  BlogLocalDataSourceImpl(this.prefs);

  @override
  Future<void> cacheBlogs(List<BlogModel> blogs) async {
    final encoded = jsonEncode(blogs.map((b) => b.toCacheJson()).toList());
    await prefs.setString(_cacheKey, encoded);
  }

  @override
  List<BlogModel> getCachedBlogs() {
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => BlogModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Set<String> getBookmarkedIds() {
    final list = prefs.getStringList(_bookmarksKey) ?? const [];
    return list.toSet();
  }

  @override
  Future<Set<String>> toggleBookmark(String blogId) async {
    final current = getBookmarkedIds();
    if (current.contains(blogId)) {
      current.remove(blogId);
    } else {
      current.add(blogId);
    }
    await prefs.setStringList(_bookmarksKey, current.toList());
    return current;
  }
}
