import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/calculate_reading_time.dart';
import 'package:blog_app/core/utils/format_deadline.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/presentation/pages/blog_viewer_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BlogCard extends StatelessWidget {
  final Blog blog;
  final Color color;
  final bool isBookmarked;
  final VoidCallback? onToggleBookmark;

  const BlogCard({
    super.key,
    required this.blog,
    required this.color,
    this.isBookmarked = false,
    this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTopic =
        blog.topics.isNotEmpty ? blog.topics.first : 'Info Kampus';
    final accentColor = AppPallete.topicColor(primaryTopic);
    final cardSurface = isDark
        ? Color.alphaBlend(
            accentColor.withValues(alpha: 0.14), AppPallete.surfaceDark)
        : Color.alphaBlend(
            accentColor.withValues(alpha: 0.12), AppPallete.surfaceLight);
    final borderColor = isDark
        ? accentColor.withValues(alpha: 0.35)
        : accentColor.withValues(alpha: 0.30);
    final titleColor =
        isDark ? AppPallete.whiteColor : AppPallete.textPrimaryLight;
    final bodyColor = isDark
        ? Colors.white.withValues(alpha: 0.72)
        : AppPallete.textSecondaryLight;
    final dateLabel = DateFormat('d MMM').format(blog.updatedAt);
    final deadlineLabel = formatDeadlineBadge(blog.deadline);
    final urgentDeadline = isDeadlineUrgent(blog.deadline);

    return Material(
      color: cardSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(context, BlogViewerPage.route(blog));
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppPallete.backgroundColor.withValues(alpha: 0.65)
                            : Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              primaryTopic,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (onToggleBookmark != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onToggleBookmark,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: isBookmarked ? AppPallete.blueColor : bodyColor,
                        ),
                      ),
                    )
                  else
                    Text(
                      '${calculateReadingTime(blog.content)}m',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: bodyColor,
                      ),
                    ),
                ],
              ),
              if (deadlineLabel != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: (urgentDeadline
                            ? AppPallete.errorColor
                            : AppPallete.orangeColor)
                        .withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Deadline: $deadlineLabel',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: urgentDeadline
                          ? AppPallete.errorColor
                          : (isDark
                              ? AppPallete.orangeColor
                              : const Color(0xFF9A6B00)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                blog.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.25,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  blog.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: bodyColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      blog.posterName ?? 'Anonim',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: bodyColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$dateLabel · ${calculateReadingTime(blog.content)}m',
                    style: TextStyle(
                      fontSize: 11,
                      color: bodyColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
