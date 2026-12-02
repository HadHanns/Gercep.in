import 'package:flutter/material.dart';

class AppPallete {
  // Brand & Semantic
  static const Color blueColor = Color(0xFF4BA3E3);
  static const Color orangeColor = Color(0xFFE2B53E);
  static const Color errorColor = Color(0xFFE05260);
  static const Color whiteColor = Colors.white;
  static const Color greyColor = Color(0xFF8E92A4);
  static const Color transparentColor = Colors.transparent;

  // Dark Theme ("Midnight Study")
  static const Color backgroundColor = Color(0xFF181820);
  static const Color surfaceDark = Color(0xFF22222E);
  static const Color borderColor = Color(0xFF343343);

  // Light Theme ("Paper Campus")
  static const Color backgroundLight = Color(0xFFF7F6F2);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE4E2DC);
  static const Color textPrimaryLight = Color(0xFF1A1B22);
  static const Color textSecondaryLight = Color(0xFF5D6070);

  // Legacy gradient tokens kept for compatibility
  static const Color gradient1 = Color.fromRGBO(247, 204, 234, 1);
  static const Color gradient2 = Color.fromRGBO(167, 160, 248, 0.6);
  static const Color gradient3 = Color.fromRGBO(146, 252, 253, 1);

  // Topic Accent Colors
  static const Color liburan = Color(0xFFEDAE49);
  static const Color tugas = Color(0xFFD1495B);
  static const Color jadwal = Color(0xFF00798C);
  static const Color materiDosen = Color(0xFF30638E);
  static const Color infoKampus = Color(0xFF3D5A80);

  static Color topicColor(String topic) {
    switch (topic) {
      case 'Liburan':
        return liburan;
      case 'Tugas':
        return tugas;
      case 'Jadwal':
        return jadwal;
      case 'Materi Dosen':
        return materiDosen;
      case 'Info Kampus':
        return infoKampus;
      default:
        return blueColor;
    }
  }
}
