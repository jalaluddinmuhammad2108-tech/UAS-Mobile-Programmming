import 'dart:async';
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../widgets/book_card.dart';
import 'detail_page.dart';

class _Category {
  final String name;
  final String query;
  final IconData icon;
  const _Category(this.name, this.query, this.icon);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = BookService();
  final _searchCtrl = TextEditingController();

  static const _allQuery = 'subject:fiction';

  static const _categories = <_Category>[
    _Category('Fiksi', 'subject:fiction', Icons.auto_stories),
    _Category('Fantasi', 'subject:fantasy', Icons.auto_fix_high),
    _Category('Sains', 'subject:science', Icons.science),
    _Category('Sejarah', 'subject:history', Icons.history_edu),
    _Category('Romansa', 'subject:romance', Icons.favorite),
    _Category('Teknologi', 'subject:programming', Icons.computer),
    _Category('Bisnis', 'subject:business', Icons.business_center),
    _Category('Biografi', 'subject:biography', Icons.person),
    _Category('Misteri', 'subject:mystery', Icons.travel_explore),
    _Category('Psikologi', 'subject:psychology', Icons.psychology),
    _Category('Seni', 'subject:art', Icons.palette),
    _Category('Anak-anak', 'subject:juvenile fiction', Icons.child_care),
  ];

  final List<Book> _books = [];
  bool _loading = false;
  bool _failed = false;
  bool _hasMore = true;
  int _page = 1;
  int _request = 0;
  Timer? _debounce;

  _Category? _category;
  String _text = '';
  String _sort = 'rating';

  String get _query {
    final cat = _category?.query;
    if (_text.isEmpty) return cat ?? _allQuery;
    return cat == null ? _text : '$_text $cat';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    final request = ++_request;
    final page = more ? _page + 1 : 1;
    setState(() {
      _loading = true;
      _failed = false;
      if (!more) _books.clear();
    });
    try {
      final result = await _service.fetchBooks(
          query: _query, sort: _sort, page: page);
      if (!mounted || request != _request) return;
      setState(() {
        final keys = _books.map((b) => b.key).toSet();
        _books.addAll(result.where((b) => keys.add(b.key)));
        _page = page;
        _hasMore = result.length == 30;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _reload() => _load();

  void _onTyping(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(text));
  }

  void _search(String text) {
    _debounce?.cancel();
    _text = text.trim();
    _reload();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchCtrl.clear();
    _text = '';
    _reload();
  }

  void _pickCategory(_Category? category) {
    _category = category;
    _reload();
  }
  void _openCategorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Kategori Buku',
                    style: Theme.of(sheetContext)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      avatar: const Icon(Icons.apps, size: 18),
                      label: const Text('Semua'),
                      selected: _category == null,
                      onSelected: (_) {
                        Navigator.pop(sheetContext);
                        _pickCategory(null);
                      },
                    ),
                    for (final c in _categories)
                      ChoiceChip(
                        avatar: Icon(c.icon, size: 18),
                        label: Text(c.name),
                        selected: _category == c,
                        onSelected: (_) {
                          Navigator.pop(sheetContext);
                          _pickCategory(c);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _buildBooks() {
    if (_books.isEmpty) {
      if (_loading) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_failed
                ? 'Gagal memuat. Periksa koneksi internet.'
                : 'Buku tidak ditemukan.'),
            TextButton(onPressed: _reload, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 0.58,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _books.length,
              itemBuilder: (context, i) => BookCard(
                book: _books[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailPage(book: _books[i])),
                ),
              ),
            ),
          ),
          if (_hasMore)
            SliverToBoxAdapter(
              child: Center(
                child: _loading
                    ? const CircularProgressIndicator()
                    : TextButton(
                  onPressed: () => _load(more: true),
                  child: Text(_failed
                      ? 'Gagal, coba lagi'
                      : 'Muat lebih banyak'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Book'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Kategori',
            onPressed: _openCategorySheet,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan',
            onSelected: (v) {
              _sort = v;
              _reload();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rating', child: Text('Rating tertinggi')),
              PopupMenuItem(value: 'new', child: Text('Terbaru')),
              PopupMenuItem(value: 'old', child: Text('Terlama')),
              PopupMenuItem(value: 'editions', child: Text('Edisi terbanyak')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onChanged: _onTyping,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Cari judul, penulis, atau topik...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Hapus',
                  onPressed: _clearSearch,
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28)),
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: _category == null
                      ? Text('Rekomendasi Fiksi',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold))
                      : Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      avatar: Icon(_category!.icon, size: 18),
                      label: Text(_category!.name),
                      onDeleted: () => _pickCategory(null),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _openCategorySheet,
                  icon: const Icon(Icons.category_outlined),
                  label: const Text('Kategori'),
                ),
              ],
            ),
          ),

          Expanded(child: _buildBooks()),
        ],
      ),
    );
  }
}