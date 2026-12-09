import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/favorite_service.dart';
import '../services/reading_service.dart';
import '../services/theme_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _avatars = ['🙂', '📚', '🦊', '🐱', '🚀'];
  List<String> _data = ['Pengguna', '', '', '🙂'];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final saved = p.getStringList('profile');
      if (saved != null && mounted) setState(() => _data = saved);
    });
  }

  Future<void> _edit() async {
    final draft = [..._data];
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Edit Profil'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  children: [
                    for (final a in _avatars)
                      ChoiceChip(
                        label: Text(a),
                        selected: draft[3] == a,
                        onSelected: (_) => update(() => draft[3] = a),
                      ),
                  ],
                ),
                for (final f in const [
                  (0, 'Nama pengguna'),
                  (1, 'Email (opsional)'),
                  (2, 'Bio singkat'),
                ])
                  TextFormField(
                    initialValue: draft[f.$1],
                    decoration: InputDecoration(labelText: f.$2),
                    onChanged: (v) => draft[f.$1] = v.trim(),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _data = draft);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('profile', draft);
  }

  Widget _stat(String label, int value) => Card(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$value', style: Theme.of(context).textTheme.headlineMedium),
        Text(label),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
              radius: 40,
              child: Text(_data[3], style: const TextStyle(fontSize: 36))),
          const SizedBox(height: 8),
          Text(_data[0].isEmpty ? 'Pengguna' : _data[0],
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
          if (_data[1].isNotEmpty)
            Text(_data[1], textAlign: TextAlign.center),
          if (_data[2].isNotEmpty)
            Text(_data[2], textAlign: TextAlign.center),
          TextButton.icon(
              onPressed: _edit,
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profil')),
          Text('Statistik Membaca',
              style: Theme.of(context).textTheme.titleMedium),
          ListenableBuilder(
            listenable: Listenable.merge([favorites, reading]),
            builder: (context, _) {
              final states = reading.status.values;
              final all = {
                ...reading.status.keys,
                ...favorites.books.map((b) => b.key),
              };
              return GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _stat('Total buku', all.length),
                  _stat('Selesai dibaca',
                      states.where((s) => s == 'done').length),
                  _stat('Buku favorit', favorites.books.length),
                  _stat('Sedang dibaca',
                      states.where((s) => s == 'reading').length),
                ],
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: darkMode,
            builder: (context, dark, _) => SwitchListTile(
              title: const Text('Mode gelap'),
              value: dark,
              onChanged: setDarkMode,
            ),
          ),
        ],
      ),
    );
  }
}