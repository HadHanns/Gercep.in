import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/calculate_reading_time.dart';
import 'package:blog_app/core/utils/format_date.dart';
import 'package:blog_app/features/auth/presentation/widgets/auth_field.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  testWidgets('BlogCard renders title, topics, and reading time without overflow',
      (tester) async {
    final blog = Blog(
      id: '1',
      posterId: 'u1',
      title: 'Pengumuman Jadwal Kuliah Semester Genap 2026',
      content: 'Detail jadwal kuliah terbaru untuk semua mahasiswa.',
      fileOrImageUrl: 'https://example.com/file.png',
      topics: const ['Jadwal', 'Info Kampus'],
      updatedAt: DateTime(2026, 2, 1, 9, 0),
      posterName: 'Admin',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 210,
            child: BlogCard(blog: blog, color: AppPallete.liburan),
          ),
        ),
      ),
    );

    expect(find.text('Pengumuman Jadwal Kuliah Semester Genap 2026'),
        findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('1m'), findsOneWidget);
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
