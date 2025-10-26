import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final StorageService _storage = StorageService();
  List<JournalEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _storage.loadEntries();
    setState(() {
      _entries = list
          .where((e) => e.imagePath != null && e.imagePath!.isNotEmpty)
          .toList()
          .reversed
          .toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_entries.isEmpty)
      return const Center(child: Text('Belum ada foto di galeri.'));
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: _entries.length,
      itemBuilder: (ctx, idx) {
        final e = _entries[idx];
        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => Dialog(
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 400,
                      child: Image.file(File(e.imagePath!), fit: BoxFit.cover),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(e.imagePath!), fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
