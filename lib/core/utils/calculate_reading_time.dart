int calculateReadingTime(String content) {
  final trimmed = content.trim();
  if (trimmed.isEmpty) {
    return 0;
  }
  final wordCount = trimmed.split(RegExp(r'\s+')).length;
  final readingTime = wordCount / 225;

  return readingTime.ceil();
}