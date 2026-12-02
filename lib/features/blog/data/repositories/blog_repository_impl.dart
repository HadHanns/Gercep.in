import 'dart:io';

import 'package:blog_app/core/error/exceptions.dart';
import 'package:blog_app/core/error/failures.dart';
import 'package:blog_app/features/blog/data/datasources/blog_local_data_source.dart';
import 'package:blog_app/features/blog/data/datasources/blog_remote_data_source.dart';
import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/domain/repositories/blog_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

class BlogRepositoryImpl implements BlogRepository {
  final BlogRemoteDataSource blogRemoteDataSource;
  final BlogLocalDataSource blogLocalDataSource;

  BlogRepositoryImpl(this.blogRemoteDataSource, this.blogLocalDataSource);

  @override
  Future<Either<Failure, Blog>> uploadBlog({
    File? fileImage,
    required String title,
    required String content,
    required String posterId,
    required List<String> topics,
    DateTime? deadline,
  }) async {
    try {
      BlogModel blogModel = BlogModel(
        id: const Uuid().v1(),
        posterId: posterId,
        title: title,
        content: content,
        fileOrImageUrl: '',
        topics: topics,
        updatedAt: DateTime.now(),
        deadline: deadline,
      );

      if (fileImage != null) {
        final fileOrImageUrl = await blogRemoteDataSource.uploadBlogFileImage(
          fileImage: fileImage,
          blog: blogModel,
        );
        blogModel = blogModel.copyWith(fileOrImageUrl: fileOrImageUrl);
      }

      final uploadedBlog = await blogRemoteDataSource.uploadBlog(blogModel);
      return right(uploadedBlog);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    }
  }

  @override
  Future<Either<Failure, Blog>> updateBlog({
    required Blog existingBlog,
    required String title,
    required String content,
    required List<String> topics,
    File? fileImage,
    DateTime? deadline,
  }) async {
    try {
      BlogModel blogModel = BlogModel(
        id: existingBlog.id,
        posterId: existingBlog.posterId,
        title: title,
        content: content,
        fileOrImageUrl: existingBlog.fileOrImageUrl,
        topics: topics,
        updatedAt: DateTime.now(),
        posterName: existingBlog.posterName,
        deadline: deadline,
      );

      if (fileImage != null) {
        final fileOrImageUrl = await blogRemoteDataSource.uploadBlogFileImage(
          fileImage: fileImage,
          blog: blogModel,
        );
        blogModel = blogModel.copyWith(fileOrImageUrl: fileOrImageUrl);
      }

      final updated = await blogRemoteDataSource.updateBlog(blogModel);
      return right(updated.copyWith(posterName: existingBlog.posterName));
    } on ServerException catch (e) {
      return left(Failure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBlog(String blogId) async {
    try {
      await blogRemoteDataSource.deleteBlog(blogId);
      return right(null);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Blog>>> getAllBlogs() async {
    try {
      final blogs = await blogRemoteDataSource.getAllBlogs();
      await blogLocalDataSource.cacheBlogs(blogs);
      return right(blogs);
    } on ServerException catch (e) {
      final cached = blogLocalDataSource.getCachedBlogs();
      if (cached.isNotEmpty) {
        return right(cached);
      }
      return left(Failure(e.message));
    }
  }
}
