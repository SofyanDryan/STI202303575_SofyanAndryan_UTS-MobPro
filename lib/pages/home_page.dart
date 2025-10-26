import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import 'add_entry_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StorageService _storage = StorageService();
  List<JournalEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _loading = true);
    final list = await _storage.loadEntries();
    // tampilkan terbaru dulu
    setState(() {
      _entries = list.reversed.toList();
      _loading = false;
    });
  }

  Future<void> _openAddPage({JournalEntry? edit}) async {
    final result =
        await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEntryPage(entry: edit)),
            )
            as JournalEntry?;
    if (result != null) {
      // muat ulang data
      await _loadEntries();
    }
  }

  Future<void> _deleteEntry(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _storage.deleteEntry(id);
      await _loadEntries();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                RefreshIndicator(
                  onRefresh: _loadEntries,
                  child: _entries.isEmpty
                      ? ListView(
                          // agar RefreshIndicator tetap bisa pull-to-refresh
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'Belum ada catatan.\nTekan tombol + untuk menambah.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _entries.length,
                          itemBuilder: (ctx, idx) {
                            final e = _entries[idx];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              child: InkWell(
                                onTap: () {
                                  // bisa membuka detail/edit
                                  _openAddPage(edit: e);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      // thumbnail
                                      if (e.imagePath != null &&
                                          e.imagePath!.isNotEmpty)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.file(
                                            File(e.imagePath!),
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      else
                                        Container(
                                          width: 72,
                                          height: 72,
                                          decoration: BoxDecoration(
                                            color: Colors.teal.shade50,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.book,
                                            size: 36,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      const SizedBox(width: 12),
                                      // title + content
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              e.title,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              e.content,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              '${e.datetime.toLocal()}'.split(
                                                '.',
                                              )[0],
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // popup menu
                                      PopupMenuButton<String>(
                                        onSelected: (v) {
                                          if (v == 'edit')
                                            _openAddPage(edit: e);
                                          if (v == 'delete') _deleteEntry(e.id);
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                /* Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton(
                    onPressed: () => _openAddPage(),
                    backgroundColor: Colors.teal,
                    child: const Icon(Icons.add),
                  ),
                ),*/
              ],
            ),
    );
  }
}
