import 'dart:io';

import 'package:blog_app/core/error/failures.dart';
import 'package:blog_app/core/usecase/usecase.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/domain/repositories/blog_repository.dart';
import 'package:fpdart/fpdart.dart';

class UploadBlog implements UseCase<Blog, UploadBlogParams> {
  final BlogRepository blogRepository;
  UploadBlog(this.blogRepository);
  @override
  Future<Either<Failure, Blog>> call(UploadBlogParams params) async {
    return await blogRepository.uploadBlog(
      fileImage: params.fileimage,
      title: params.title,
      content: params.content,
      posterId: params.posterId,
      topics: params.topics,
      deadline: params.deadline,
    );
  }
}

class UploadBlogParams {
  final String posterId;
  final String title;
  final String content;
  final File? fileimage;
  final List<String> topics;
  final DateTime? deadline;

  UploadBlogParams({
    required this.posterId,
    required this.title,
    required this.content,
    this.fileimage,
    required this.topics,
    this.deadline,
  });
}
