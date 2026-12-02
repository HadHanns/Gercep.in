import 'dart:io';

import 'package:blog_app/core/error/failures.dart';
import 'package:blog_app/core/usecase/usecase.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/domain/repositories/blog_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateBlog implements UseCase<Blog, UpdateBlogParams> {
  final BlogRepository blogRepository;
  UpdateBlog(this.blogRepository);

  @override
  Future<Either<Failure, Blog>> call(UpdateBlogParams params) async {
    return await blogRepository.updateBlog(
      existingBlog: params.existingBlog,
      title: params.title,
      content: params.content,
      topics: params.topics,
      fileImage: params.fileImage,
      deadline: params.deadline,
    );
  }
}

class UpdateBlogParams {
  final Blog existingBlog;
  final String title;
  final String content;
  final List<String> topics;
  final File? fileImage;
  final DateTime? deadline;

  UpdateBlogParams({
    required this.existingBlog,
    required this.title,
    required this.content,
    required this.topics,
    this.fileImage,
    this.deadline,
  });
}
