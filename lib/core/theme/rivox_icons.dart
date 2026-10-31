import 'package:flutter/material.dart';

/// One icon family (Material Symbols Outlined) for nav and key actions.
abstract final class RivoxIcons {
  static const double navSize = 24;
  static const double inlineSize = 22;

  static const IconData today = Icons.home_outlined;
  static const IconData todaySelected = Icons.home_rounded;

  static const IconData ask = Icons.chat_bubble_outline_rounded;
  static const IconData askSelected = Icons.chat_bubble_rounded;

  static const IconData path = Icons.signpost_outlined;
  static const IconData pathSelected = Icons.signpost_rounded;

  static const IconData you = Icons.account_circle_outlined;
  static const IconData youSelected = Icons.account_circle_rounded;

  static const IconData progress = Icons.insights_outlined;
  static const IconData libraryUpload = Icons.folder_special_outlined;
  static const IconData streak = Icons.local_fire_department_outlined;
}
