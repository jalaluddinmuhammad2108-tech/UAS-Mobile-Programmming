import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final darkMode = ValueNotifier<bool>(false);

Future<void> loadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  darkMode.value = prefs.getBool('dark') ?? false;
}

Future<void> setDarkMode(bool value) async {
  darkMode.value = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('dark', value);
}