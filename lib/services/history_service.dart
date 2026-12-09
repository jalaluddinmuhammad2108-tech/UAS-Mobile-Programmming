import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

final history = HistoryService();

class HistoryService extends ChangeNotifier {
  List<Book> books = [];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    books = (prefs.getStringList('history') ?? <String>[])
        .map((e) => Book.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> removeAll(Set<String> keys) async {
    books = books.where((b) => !keys.contains(b.key)).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'history', books.map((b) => jsonEncode(b.toJson())).toList());
  }

  Future<void> add(Book book) async {
    final prefs = await SharedPreferences.getInstance();
    books = [book, ...books.where((b) => b.key != book.key)].take(20).toList();
    notifyListeners();
    await prefs.setStringList(
        'history', books.map((b) => jsonEncode(b.toJson())).toList());
  }
}