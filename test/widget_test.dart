import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/calculate_reading_time.dart';
import 'package:blog_app/core/utils/format_date.dart';
import 'package:blog_app/core/utils/format_deadline.dart';
import 'package:blog_app/features/auth/presentation/widgets/auth_field.dart';
import 'package:blog_app/features/blog/data/datasources/blog_local_data_source.dart';
import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('calculateReadingTime', () {
    test('returns 0 for empty or whitespace content', () {
      expect(calculateReadingTime(''), 0);
      expect(calculateReadingTime('   \n\t  '), 0);
    });

    test('returns 1 for short content and scales at 225 wpm', () {
      expect(calculateReadingTime('Hello world'), 1);
      final words226 = List.filled(226, 'word').join(' ');
      expect(calculateReadingTime(words226), 2);
    });
  });

  test('formatDateAndTime formats expected pattern', () {
    final dt = DateTime(2025, 1, 4, 22, 30);
    expect(formatDateAndTime(dt), '4 Jan, 2025 - 10:30 PM');
  });

  group('formatDeadlineBadge & isDeadlineUrgent', () {
    final now = DateTime(2026, 12, 2, 10, 0);

    test('handles null, past, today, tomorrow, and future dates', () {
      expect(formatDeadlineBadge(null, now: now), isNull);
      expect(formatDeadlineBadge(DateTime(2026, 12, 1), now: now), 'Lewat');
      expect(formatDeadlineBadge(DateTime(2026, 12, 2, 23, 59), now: now),
          'Hari ini');
      expect(formatDeadlineBadge(DateTime(2026, 12, 3), now: now), 'Besok');
      expect(formatDeadlineBadge(DateTime(2026, 12, 5), now: now), 'H-3');
    });

    test('marks past, today, and tomorrow as urgent', () {
      expect(isDeadlineUrgent(null, now: now), isFalse);
      expect(isDeadlineUrgent(DateTime(2026, 12, 1), now: now), isTrue);
      expect(isDeadlineUrgent(DateTime(2026, 12, 2), now: now), isTrue);
      expect(isDeadlineUrgent(DateTime(2026, 12, 3), now: now), isTrue);
      expect(isDeadlineUrgent(DateTime(2026, 12, 4), now: now), isFalse);
    });
  });

  test('BlogModel toCacheJson and fromJson preserve deadline and posterName',
      () {
    final model = BlogModel(
      id: 'b1',
      posterId: 'u1',
      title: 'Tugas Basis Data',
      content: 'Kumpulkan ERD',
      fileOrImageUrl: '',
      topics: const ['Tugas'],
      updatedAt: DateTime(2026, 12, 2, 9, 0),
      posterName: 'Dr. Rina',
      deadline: DateTime(2026, 12, 5),
    );

    final restored = BlogModel.fromJson(model.toCacheJson());
    expect(restored.id, 'b1');
    expect(restored.posterName, 'Dr. Rina');
    expect(restored.deadline, DateTime(2026, 12, 5));
    expect(restored.fileOrImageUrl, '');
  });

  test('BlogLocalDataSourceImpl caches blogs and toggles bookmarks', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final local = BlogLocalDataSourceImpl(prefs);

    final sample = BlogModel(
      id: 'b1',
      posterId: 'u1',
      title: 'Info UTS',
      content: 'Jadwal baru',
      fileOrImageUrl: '',
      topics: const ['Jadwal'],
      updatedAt: DateTime(2026, 12, 2),
      posterName: 'Dekanat',
    );

    await local.cacheBlogs([sample]);
    final cached = local.getCachedBlogs();
    expect(cached.length, 1);
    expect(cached.first.title, 'Info UTS');

    final added = await local.toggleBookmark('b1');
    expect(added.contains('b1'), isTrue);

    final removed = await local.toggleBookmark('b1');
    expect(removed.contains('b1'), isFalse);
  });

  testWidgets(
      'BlogCard renders title, topics, deadline badge, and bookmark icon',
      (tester) async {
    var toggled = false;
    final blog = Blog(
      id: '1',
      posterId: 'u1',
      title: 'Pengumuman Jadwal Kuliah Semester Genap 2026',
      content: 'Detail jadwal kuliah terbaru untuk semua mahasiswa.',
      fileOrImageUrl: '',
      topics: const ['Jadwal', 'Info Kampus'],
      updatedAt: DateTime(2026, 2, 1, 9, 0),
      posterName: 'Admin',
      deadline: DateTime.now().add(const Duration(days: 2)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 190,
            height: 230,
            child: BlogCard(
              blog: blog,
              color: AppPallete.liburan,
              isBookmarked: true,
              onToggleBookmark: () => toggled = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pengumuman Jadwal Kuliah Semester Genap 2026'),
        findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.textContaining('Deadline:'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark_rounded));
    expect(toggled, isTrue);
  });

  testWidgets('AuthField validates empty input', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: AuthField(hintText: 'Email', controller: controller),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Please Enter Email !'), findsOneWidget);
  });
}
