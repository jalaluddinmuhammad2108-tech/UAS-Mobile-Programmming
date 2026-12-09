import 'package:flutter/material.dart';

AppBar selectionBar(String title, Set<String> selected,
    VoidCallback onCancel, VoidCallback onDelete) {
  if (selected.isEmpty) return AppBar(title: Text(title));
  return AppBar(
    leading: IconButton(
      icon: const Icon(Icons.close),
      tooltip: 'Batalkan pilihan',
      onPressed: onCancel,
    ),
    title: Text('${selected.length} dipilih'),
    actions: [
      Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.delete),
          tooltip: 'Hapus',
          onPressed: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: Text('Hapus dari ${title.toLowerCase()}?'),
                content: Text(
                  'Apakah Anda ingin menghapus ${selected.length} buku '
                      'dari ${title.toLowerCase()}?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            );
            if (yes == true) onDelete();
          },
        ),
      ),
    ],
  );
}