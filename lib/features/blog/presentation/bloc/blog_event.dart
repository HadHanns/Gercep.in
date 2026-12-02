part of 'blog_bloc.dart';

@immutable
sealed class BlogEvent {}

final class BlogUpload extends BlogEvent {
  final String posterId;
  final String title;
  final String content;
  final File? fileimage;
  final List<String> topics;
  final DateTime? deadline;

  BlogUpload({
    required this.posterId,
    required this.title,
    required this.content,
    this.fileimage,
    required this.topics,
    this.deadline,
  });
}

final class BlogUpdate extends BlogEvent {
  final Blog existingBlog;
  final String title;
  final String content;
  final List<String> topics;
  final File? fileimage;
  final DateTime? deadline;

  BlogUpdate({
    required this.existingBlog,
    required this.title,
    required this.content,
    required this.topics,
    this.fileimage,
    this.deadline,
  });
}

final class BlogDelete extends BlogEvent {
  final String blogId;
  BlogDelete(this.blogId);
}

final class BlogFetchAllBlogs extends BlogEvent {}
