class Blog {
  final String id;
  final String posterId;
  final String title;
  final String content;
  final String fileOrImageUrl;
  final List<String> topics;
  final DateTime updatedAt;
  final String? posterName;
  final DateTime? deadline;

  Blog({
    required this.id,
    required this.posterId,
    required this.title,
    required this.content,
    required this.fileOrImageUrl,
    required this.topics,
    required this.updatedAt,
    this.posterName,
    this.deadline,
  });
}
