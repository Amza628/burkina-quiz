import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_helper.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.dark) {
    _charger();
  }

  Future<void> _charger() async {
    final val = await DatabaseHelper.instance.getSetting('theme');
    state = val == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> basculer() async {
    final nouveau = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await DatabaseHelper.instance.setSetting(
      'theme',
      nouveau == ThemeMode.light ? 'light' : 'dark',
    );
    state = nouveau;
  }

  bool get estSombre => state == ThemeMode.dark;
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>(
  (ref) => ThemeNotifier(),
);
