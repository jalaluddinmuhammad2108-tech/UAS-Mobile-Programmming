import 'package:book_app/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson membaca data dari API', () {
    final book = Book.fromJson({
      'key': '/works/OL1W',
      'title': 'Contoh',
      'author_name': ['A', 'B'],
    });
    expect(book.title, 'Contoh');
    expect(book.authorText, 'A, B');
    expect(book.coverUrl(), isNull);
  });

  test('toJson bisa dibaca kembali', () {
    final book = Book.fromJson({'key': '/works/OL2W', 'cover_i': 5});
    final copy = Book.fromJson(book.toJson());
    expect(copy.key, book.key);
    expect(copy.coverId, 5);
  });
}