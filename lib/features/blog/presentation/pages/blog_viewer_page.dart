import 'dart:io';

import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/calculate_reading_time.dart';
import 'package:blog_app/core/utils/format_date.dart';
import 'package:blog_app/core/utils/show_snackbar.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class BlogViewerPage extends StatefulWidget {
  static route(Blog blog) => MaterialPageRoute(
        builder: (context) => BlogViewerPage(
          blog: blog,
        ),
      );

  final Blog blog;
  const BlogViewerPage({
    super.key,
    required this.blog,
  });

  @override
  State<BlogViewerPage> createState() => _BlogViewerPageState();
}

class _BlogViewerPageState extends State<BlogViewerPage> {
  bool _isDownloading = false;

  Future<void> _downloadFile(String url) async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        throw Exception('Failed to download file (HTTP ${response.statusCode})');
      }

      String fileName = Uri.parse(url).pathSegments.isNotEmpty
          ? Uri.parse(url).pathSegments.last
          : 'attachment';

      if (!fileName.contains('.')) {
        final mimeType = response.headers['content-type'];
        if (mimeType != null) {
          if (mimeType.contains('image/')) {
            fileName += '.jpg';
          } else if (mimeType.contains('application/pdf')) {
            fileName += '.pdf';
          } else {
            fileName += '.bin';
          }
        }
      }

      final uuid = const Uuid().v4();
      final uniqueFileName =
          '${path.basenameWithoutExtension(fileName)}_$uuid${path.extension(fileName)}';

      final directory = await getApplicationDocumentsDirectory();
      final filePath = path.join(directory.path, uniqueFileName);

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      if (mounted) {
        showSnackBar(context, 'Saved to $uniqueFileName');
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Download failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final blog = widget.blog;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor =
        isDark ? Colors.white.withValues(alpha: 0.65) : AppPallete.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          blog.topics.isNotEmpty ? blog.topics.first : 'Detail Info',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Download Lampiran',
            onPressed: _isDownloading
                ? null
                : () => _downloadFile(blog.fileOrImageUrl),
            icon: _isDownloading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (blog.topics.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: blog.topics.map((topic) {
                      final color = AppPallete.topicColor(topic);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          topic,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  blog.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${blog.posterName ?? 'Anonim'}  •  ${formatDateAndTime(blog.updatedAt)}  •  ${calculateReadingTime(blog.content)} min read',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: secondaryColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    blog.fileOrImageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        height: 180,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDark
                                ? AppPallete.borderColor
                                : AppPallete.borderLight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.attach_file, size: 24),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'File lampiran tersedia. Tekan ikon download atau tombol di bawah untuk menyimpan.',
                                style: TextStyle(fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isDownloading
                      ? null
                      : () => _downloadFile(blog.fileOrImageUrl),
                  icon: _isDownloading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded),
                  label: Text(
                    _isDownloading ? 'Mengunduh...' : 'Download Lampiran',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  blog.content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.75,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
