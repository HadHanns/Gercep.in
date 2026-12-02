import 'dart:io';

import 'package:blog_app/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:blog_app/core/common/widgets/loader.dart';
import 'package:blog_app/core/constants/constants.dart';
import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/pick_image.dart';
import 'package:blog_app/core/utils/show_snackbar.dart';
import 'package:blog_app/features/blog/domain/entities/blog.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:blog_app/features/blog/presentation/pages/blog_page.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_editor.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AddNewBlogPage extends StatefulWidget {
  static route({Blog? blog}) => MaterialPageRoute(
        builder: (context) => AddNewBlogPage(existingBlog: blog),
      );

  final Blog? existingBlog;

  const AddNewBlogPage({super.key, this.existingBlog});

  @override
  State<AddNewBlogPage> createState() => _AddNewBlogPageState();
}

class _AddNewBlogPageState extends State<AddNewBlogPage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  List<String> selectedTopics = [];
  File? fileOrImage;
  DateTime? selectedDeadline;

  bool get _isEditing => widget.existingBlog != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingBlog;
    if (existing != null) {
      titleController.text = existing.title;
      contentController.text = existing.content;
      selectedTopics = List<String>.from(existing.topics);
      selectedDeadline = existing.deadline;
    }
  }

  void selectImageOrFile() async {
    final pickedFileOrImage = await pickFileOrImage();
    if (pickedFileOrImage != null) {
      setState(() {
        fileOrImage = pickedFileOrImage;
      });
    }
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final initial = selectedDeadline ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(2020)) ? now : initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => selectedDeadline = picked);
    }
  }

  Widget displayFileOrImage(File file) {
    final fileName = file.path.split('/').last.toLowerCase();

    if (fileName.endsWith('.jpg') ||
        fileName.endsWith('.png') ||
        fileName.endsWith('.jpeg') ||
        fileName.endsWith('.gif') ||
        fileName.endsWith('.webp')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          file,
          fit: BoxFit.cover,
          height: 200,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) => const Center(
            child: Text('Error displaying image.',
                style: TextStyle(color: Colors.red)),
          ),
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.insert_drive_file,
                  size: 80, color: Colors.blueGrey),
              const SizedBox(height: 10),
              Text(
                'Selected file: $fileName',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
  }

  void uploadBlog() {
    if (!formKey.currentState!.validate()) return;
    if (selectedTopics.isEmpty) {
      showSnackBar(context, 'Pilih minimal satu topik.');
      return;
    }

    if (_isEditing) {
      context.read<BlogBloc>().add(
            BlogUpdate(
              existingBlog: widget.existingBlog!,
              title: titleController.text.trim(),
              content: contentController.text.trim(),
              topics: selectedTopics,
              fileimage: fileOrImage,
              deadline: selectedDeadline,
            ),
          );
      return;
    }

    final userState = context.read<AppUserCubit>().state;
    if (userState is! AppUserLoggedIn) {
      showSnackBar(context, 'Silakan login kembali.');
      return;
    }
    context.read<BlogBloc>().add(
          BlogUpload(
            posterId: userState.user.id,
            title: titleController.text.trim(),
            content: contentController.text.trim(),
            fileimage: fileOrImage,
            topics: selectedTopics,
            deadline: selectedDeadline,
          ),
        );
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasExistingAttachment =
        _isEditing && widget.existingBlog!.fileOrImageUrl.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Info' : 'Buat Info'),
        actions: [
          IconButton(
            tooltip: _isEditing ? 'Simpan Perubahan' : 'Publikasikan',
            onPressed: uploadBlog,
            icon: const Icon(Icons.done_rounded),
          ),
        ],
      ),
      body: BlocConsumer<BlogBloc, BlogState>(
        listener: (context, state) {
          if (state is BlogFailure) {
            showSnackBar(context, state.error);
          } else if (state is BlogUploadSuccess || state is BlogUpdateSuccess) {
            Navigator.pushAndRemoveUntil(
              context,
              BlogPage.route(),
              (route) => false,
            );
          }
        },
        builder: (context, state) {
          if (state is BlogLoading) {
            return const Loader();
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fileOrImage != null
                        ? GestureDetector(
                            onTap: selectImageOrFile,
                            child: displayFileOrImage(fileOrImage!),
                          )
                        : GestureDetector(
                            onTap: selectImageOrFile,
                            child: DottedBorder(
                              color: AppPallete.borderColor,
                              dashPattern: const [10, 4],
                              radius: const Radius.circular(12),
                              borderType: BorderType.RRect,
                              strokeCap: StrokeCap.round,
                              child: SizedBox(
                                height: 112,
                                width: double.infinity,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.folder_open, size: 30),
                                    const SizedBox(height: 10),
                                    Text(
                                      hasExistingAttachment
                                          ? 'Ganti File atau Gambar (Opsional)'
                                          : 'Pilih File atau Gambar (Opsional)',
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: Constants.topics
                            .map(
                              (e) => Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: GestureDetector(
                                  onTap: () {
                                    if (selectedTopics.contains(e)) {
                                      selectedTopics.remove(e);
                                    } else {
                                      selectedTopics.add(e);
                                    }
                                    setState(() {});
                                  },
                                  child: Chip(
                                    label: Text(
                                      e,
                                      style: TextStyle(
                                        color: selectedTopics.contains(e)
                                            ? Colors.white
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                      ),
                                    ),
                                    color: WidgetStateProperty.all(
                                      selectedTopics.contains(e)
                                          ? const Color.fromARGB(
                                              255, 85, 197, 89)
                                          : null,
                                    ),
                                    side: selectedTopics.contains(e)
                                        ? null
                                        : const BorderSide(
                                            color: AppPallete.borderColor,
                                          ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDeadline,
                            icon: const Icon(Icons.event_outlined, size: 18),
                            label: Text(
                              selectedDeadline == null
                                  ? 'Tambah Deadline (Opsional)'
                                  : 'Deadline: ${DateFormat('d MMM yyyy').format(selectedDeadline!)}',
                            ),
                          ),
                        ),
                        if (selectedDeadline != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Hapus Deadline',
                            onPressed: () =>
                                setState(() => selectedDeadline = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    BlogEditor(
                      controller: titleController,
                      hintText: 'Judul Info',
                    ),
                    const SizedBox(height: 12),
                    BlogEditor(
                      controller: contentController,
                      hintText: 'Isi / Catatan Lengkap',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
