import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

final favorites = FavoriteService();

class FavoriteService extends ChangeNotifier {
  static const _storageKey = 'favorites';
  final Map<String, Book> _books = {};

  List<Book> get books => _books.values.toList();

  bool contains(Book book) => _books.containsKey(book.key);
  Future<void> removeAll(Set<String> keys) async {
    _books.removeWhere((key, _) => keys.contains(key));
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey,
        _books.values.map((b) => jsonEncode(b.toJson())).toList());
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    for (final item in prefs.getStringList(_storageKey) ?? <String>[]) {
      final book = Book.fromJson(jsonDecode(item) as Map<String, dynamic>);
      _books[book.key] = book;
    }
    notifyListeners();
  }

  Future<void> toggle(Book book) async {
    if (_books.remove(book.key) == null) _books[book.key] = book;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _books.values.map((b) => jsonEncode(b.toJson())).toList(),
    );
  }
}