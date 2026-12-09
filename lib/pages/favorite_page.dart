import 'package:flutter/material.dart';
import '../services/favorite_service.dart';
import '../widgets/book_card.dart';
import '../widgets/selection_bar.dart';
import 'detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final _selected = <String>{}; // key buku yang sedang dipilih

  void _toggle(String key) => setState(() {
    if (!_selected.remove(key)) _selected.add(key);
  });

  void _cancel() => setState(_selected.clear);

  Future<void> _delete() async {
    await favorites.removeAll({..._selected});
    if (mounted) _cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: selectionBar('Favorit', _selected, _cancel, _delete),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final books = favorites.books;
          if (books.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada favorit. Buka sebuah buku lalu tekan ikon hati.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.58,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: books.length,
            itemBuilder: (context, i) {
              final book = books[i];
              return GestureDetector(
                onLongPress: () => _toggle(book.key),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BookCard(
                      book: book,
                      onTap: () {
                        if (_selected.isNotEmpty) {
                          _toggle(book.key);
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(book: book),
                          ),
                        );
                      },
                    ),
                    if (_selected.contains(book.key))
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: CircleAvatar(child: Icon(Icons.check)),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}