import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color paperCream = Color(0xFFFDFBF0);
  static const Color surfaceWarm = Color(0xFFFFFFFF);
  static const Color paperMuted = Color(0xFFF3EEDB);
  static const Color borderWarm = Color(0xFFCFC7B2);

  static const Color slateBlue = Color(0xFF587A96);
  static const Color slateBlueDeep = Color(0xFF466885);
  static const Color skyPowder = Color(0xFF9CC8EC);
  static const Color skyWash = Color(0xFFE8F2FA);
  static const Color skyBorder = Color(0xFFBDD4E7);

  static const Color butterWarm = Color(0xFFF5E199);
  static const Color inkCharcoal = Color(0xFF16191D);
  static const Color inkSecondary = Color(0xFF585E66);

  static const Color alertRed = Color(0xFFB83838);
  static const Color alertRoseBg = Color(0xFFFCECEB);
  static const Color alertRoseCard = Color(0xFFFDF5F4);
  static const Color alertRoseBorder = Color(0xFFE3A6A6);

  static const Color pastelMint = Color(0xFFCFE8D5);
  static const Color pastelLilac = Color(0xFFE3E0F5);
  static const Color pastelLime = Color(0xFFEAF0B6);
  static const Color dockDark = Color(0xFF14181F);
}

Color pastelColorForKey(String key) {
  switch (key.toLowerCase()) {
    case 'bubblegum':
    case 'pink':
    case 'pastelpink':
      return AppColors.alertRoseBg;
    case 'butter':
    case 'yellow':
    case 'pastelbutter':
      return AppColors.butterWarm;
    case 'mint':
    case 'green':
    case 'pastelmint':
      return AppColors.pastelMint;
    case 'lilac':
    case 'purple':
    case 'pastellilac':
      return AppColors.pastelLilac;
    case 'lime':
    case 'pastellime':
      return AppColors.pastelLime;
    case 'sky':
    case 'blue':
    case 'pastelsky':
    default:
      return AppColors.skyWash;
  }
}
