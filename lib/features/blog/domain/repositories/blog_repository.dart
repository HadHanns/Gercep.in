import 'dart:io';

import 'package:blog_app/core/error/failures.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class BlogRepository {
  Future<Either<Failure, Blog>> uploadBlog({
    File? fileImage,
    required String title,
    required String content,
    required String posterId,
    required List<String> topics,
    DateTime? deadline,
  });

  Future<Either<Failure, Blog>> updateBlog({
    required Blog existingBlog,
    required String title,
    required String content,
    required List<String> topics,
    File? fileImage,
    DateTime? deadline,
  });

  Future<Either<Failure, void>> deleteBlog(String blogId);

  Future<Either<Failure, List<Blog>>> getAllBlogs();
}
