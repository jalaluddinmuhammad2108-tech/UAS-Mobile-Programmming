import 'package:flutter/material.dart';
import '../services/history_service.dart';
import '../widgets/selection_bar.dart';
import 'detail_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _selected = <String>{};

  void _toggle(String key) => setState(() {
    if (!_selected.remove(key)) _selected.add(key);
  });

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.menu_book);
    return Scaffold(
      appBar: selectionBar('Riwayat', _selected,
              () => setState(_selected.clear), () async {
            await history.removeAll({..._selected});
            setState(_selected.clear);
          }),
      body: ListenableBuilder(
        listenable: history,
        builder: (context, _) {
          if (history.books.isEmpty) {
            return const Center(child: Text('Belum ada buku yang dilihat.'));
          }
          return ListView(
            children: [
              for (final book in history.books)
                ListTile(
                  selected: _selected.contains(book.key),
                  leading: SizedBox(
                    width: 24,
                    height: 24,
                    child: book.coverUrl('S') == null
                        ? icon
                        : Image.network(book.coverUrl('S')!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => icon),
                  ),
                  title: Text(book.title),
                  subtitle: Text(book.authorText),
                  trailing: _selected.contains(book.key)
                      ? const Icon(Icons.check_circle)
                      : null,
                  onLongPress: () => _toggle(book.key),
                  onTap: () => _selected.isNotEmpty
                      ? _toggle(book.key)
                      : Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DetailPage(book: book))),
                ),
            ],
          );
        },
      ),
    );
  }
}