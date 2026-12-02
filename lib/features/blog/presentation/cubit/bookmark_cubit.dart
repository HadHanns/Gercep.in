import 'package:blog_app/features/blog/data/datasources/blog_local_data_source.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookmarkCubit extends Cubit<Set<String>> {
  final BlogLocalDataSource _localDataSource;

  BookmarkCubit(this._localDataSource)
      : super(_localDataSource.getBookmarkedIds());

  Future<void> toggle(String blogId) async {
    final updated = await _localDataSource.toggleBookmark(blogId);
    emit(Set<String>.from(updated));
  }

  bool isBookmarked(String blogId) => state.contains(blogId);
}
