import 'package:blog_app/core/common/widgets/loader.dart';
import 'package:blog_app/core/constants/constants.dart';
import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/theme/theme_cubit.dart';
import 'package:blog_app/core/utils/show_snackbar.dart';
import 'package:blog_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:blog_app/features/blog/presentation/cubit/bookmark_cubit.dart';
import 'package:blog_app/features/blog/presentation/pages/add_blog_new_page.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlogPage extends StatefulWidget {
  static route() => MaterialPageRoute(
        builder: (context) => const BlogPage(),
      );
  const BlogPage({super.key});

  @override
  State<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  final _searchController = TextEditingController();
  String? selectedTopic;
  bool _showBookmarksOnly = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<BlogBloc>().add(BlogFetchAllBlogs());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshBlogs() async {
    context.read<BlogBloc>().add(BlogFetchAllBlogs());
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Yakin ingin keluar dari GercepIn?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(AuthLogout());
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppPallete.whiteColor : AppPallete.textPrimaryLight;

    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
            children: const [
              TextSpan(text: 'Gercep '),
              TextSpan(
                text: 'In!',
                style: TextStyle(color: AppPallete.blueColor),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, AddNewBlogPage.route());
        },
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: AppPallete.blueColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text(
          'Buat Info',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: BlocConsumer<BlogBloc, BlogState>(
        listener: (context, state) {
          if (state is BlogFailure) {
            showSnackBar(context, state.error);
          }
        },
        builder: (context, state) {
          if (state is BlogLoading) {
            return const Loader();
          }
          if (state is BlogFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Gagal memuat info kampus.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refreshBlogs,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is BlogDisplaySucccess) {
            return BlocBuilder<BookmarkCubit, Set<String>>(
              builder: (context, bookmarkedIds) {
                final query = _searchQuery.trim().toLowerCase();
                final filteredBlogs = state.blogs.where((blog) {
                  final matchesTopic = selectedTopic == null ||
                      blog.topics.contains(selectedTopic);
                  final matchesBookmark =
                      !_showBookmarksOnly || bookmarkedIds.contains(blog.id);
                  final matchesQuery = query.isEmpty ||
                      blog.title.toLowerCase().contains(query) ||
                      blog.content.toLowerCase().contains(query) ||
                      (blog.posterName?.toLowerCase().contains(query) ?? false);
                  return matchesTopic && matchesBookmark && matchesQuery;
                }).toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Cari tugas, jadwal, atau materi...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Hapus pencarian',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          _TopicFilterChip(
                            label: 'Semua',
                            selected:
                                selectedTopic == null && !_showBookmarksOnly,
                            onTap: () => setState(() {
                              selectedTopic = null;
                              _showBookmarksOnly = false;
                            }),
                          ),
                          _TopicFilterChip(
                            label: 'Tersimpan',
                            selected: _showBookmarksOnly,
                            onTap: () => setState(() {
                              _showBookmarksOnly = !_showBookmarksOnly;
                            }),
                          ),
                          ...Constants.topics.map(
                            (topic) => _TopicFilterChip(
                              label: topic,
                              selected: selectedTopic == topic,
                              onTap: () => setState(() {
                                selectedTopic =
                                    selectedTopic == topic ? null : topic;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshBlogs,
                        child: filteredBlogs.isEmpty
                            ? ListView(
                                children: [
                                  const SizedBox(height: 120),
                                  Center(
                                    child: Text(
                                      _showBookmarksOnly
                                          ? 'Belum ada info tersimpan.'
                                          : 'Belum ada info yang cocok.',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: AppPallete.greyColor,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : LayoutBuilder(
                                builder: (context, constraints) {
                                  final width = constraints.maxWidth;
                                  final crossAxisCount = width >= 1000
                                      ? 4
                                      : width >= 640
                                          ? 3
                                          : 2;
                                  return GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      8,
                                      16,
                                      88,
                                    ),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxisCount,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.85,
                                    ),
                                    itemCount: filteredBlogs.length,
                                    itemBuilder: (context, index) {
                                      final blog = filteredBlogs[index];
                                      final topic = blog.topics.isNotEmpty
                                          ? blog.topics.first
                                          : 'Info Kampus';
                                      return BlogCard(
                                        blog: blog,
                                        color: AppPallete.topicColor(topic),
                                        isBookmarked:
                                            bookmarkedIds.contains(blog.id),
                                        onToggleBookmark: () => context
                                            .read<BookmarkCubit>()
                                            .toggle(blog.id),
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TopicFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopicFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg =
        isDark ? AppPallete.blueColor : AppPallete.textPrimaryLight;
    final selectedFg = Colors.white;
    final unselectedFg =
        isDark ? AppPallete.whiteColor : AppPallete.textPrimaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? selectedFg : unselectedFg,
          ),
        ),
        selected: selected,
        selectedColor: selectedBg,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
