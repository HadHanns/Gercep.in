import 'package:blog_app/features/blog/domain/entities/blog.dart';

class BlogModel extends Blog {
  BlogModel({
    required super.id,
    required super.posterId,
    required super.title,
    required super.content,
    required super.fileOrImageUrl,
    required super.topics,
    required super.updatedAt,
    super.posterName,
    super.deadline,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'poster_id': posterId,
      'title': title,
      'content': content,
      'fileorimage_url': fileOrImageUrl,
      'topics': topics,
      'updated_at': updatedAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCacheJson() {
    return <String, dynamic>{
      ...toJson(),
      'poster_name': posterName,
    };
  }

  factory BlogModel.fromJson(Map<String, dynamic> map) {
    return BlogModel(
      id: map['id'] as String,
      posterId: map['poster_id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      fileOrImageUrl: (map['fileorimage_url'] as String?) ?? '',
      topics: List<String>.from(map['topics'] ?? []),
      updatedAt: map['updated_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['updated_at'] as String),
      posterName: map['poster_name'] as String?,
      deadline: map['deadline'] == null
          ? null
          : DateTime.tryParse(map['deadline'] as String),
    );
  }

  BlogModel copyWith({
    String? id,
    String? posterId,
    String? title,
    String? content,
    String? fileOrImageUrl,
    List<String>? topics,
    DateTime? updatedAt,
    String? posterName,
    DateTime? deadline,
    bool clearDeadline = false,
  }) {
    return BlogModel(
      id: id ?? this.id,
      posterId: posterId ?? this.posterId,
      title: title ?? this.title,
      content: content ?? this.content,
      fileOrImageUrl: fileOrImageUrl ?? this.fileOrImageUrl,
      topics: topics ?? this.topics,
      updatedAt: updatedAt ?? this.updatedAt,
      posterName: posterName ?? this.posterName,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
    );
  }
}
