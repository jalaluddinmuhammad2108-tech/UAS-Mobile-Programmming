import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final reading = ReadingService();

class ReadingService extends ChangeNotifier {
  Map<String, String> status = {}; // key buku -> 'reading' / 'done'

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    status = Map<String, String>.from(
        jsonDecode(prefs.getString('reading') ?? '{}') as Map);
  }

  Future<void> set(String key, String? value) async {
    value == null ? status.remove(key) : status[key] = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reading', jsonEncode(status));
  }
}