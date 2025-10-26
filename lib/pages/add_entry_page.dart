import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';

class AddEntryPage extends StatefulWidget {
  final JournalEntry? entry; // null = new, non-null = edit
  const AddEntryPage({super.key, this.entry});

  @override
  State<AddEntryPage> createState() => _AddEntryPageState();
}

class _AddEntryPageState extends State<AddEntryPage> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  File? _pickedImage;
  Uint8List? _webImageBytes;

  final StorageService _storage = StorageService();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _titleCtrl.text = widget.entry!.title;
      _contentCtrl.text = widget.entry!.content;
      _selectedDate = widget.entry!.datetime;
      _selectedTime = TimeOfDay.fromDateTime(widget.entry!.datetime);
      if (!kIsWeb && widget.entry!.imagePath != null) {
        _pickedImage = File(widget.entry!.imagePath!);
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _pickedImage = null;
        });
      } else {
        setState(() {
          _pickedImage = File(file.path);
          _webImageBytes = null;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (t != null) setState(() => _selectedTime = t);
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Masukkan judul')));
      return;
    }

    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    String? imagePath;
    if (!kIsWeb && _pickedImage != null) {
      final id = const Uuid().v4();
      final newName = 'img_$id.jpg';
      imagePath = await _storage.saveImageFile(_pickedImage!, newName);
    }

    if (widget.entry != null) {
      final updated = JournalEntry(
        id: widget.entry!.id,
        title: title,
        content: content,
        imagePath: imagePath ?? widget.entry!.imagePath,
        datetime: dt,
      );
      await _storage.updateEntry(updated);
      if (!mounted) return;
      Navigator.pop(context, updated);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Catatan diperbarui')));
    } else {
      final entry = JournalEntry(
        id: const Uuid().v4(),
        title: title,
        content: content,
        imagePath: imagePath,
        datetime: dt,
      );
      await _storage.addEntry(entry);
      if (!mounted) return;
      Navigator.pop(context, entry);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Catatan disimpan')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Catatan' : 'Tambah Catatan'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              // Title
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul'),
              ),
              const SizedBox(height: 12),
              // Content
              TextField(
                controller: _contentCtrl,
                decoration: const InputDecoration(labelText: 'Isi'),
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              // Date & Time row
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text('${_selectedDate.toLocal()}'.split(' ')[0]),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(_selectedTime.format(context)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Image preview
              if (kIsWeb && _webImageBytes != null)
                Image.memory(_webImageBytes!, height: 180, fit: BoxFit.cover)
              else if (!kIsWeb && _pickedImage != null)
                Image.file(_pickedImage!, height: 180, fit: BoxFit.cover),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo),
                label: const Text('Pilih Foto dari Galeri'),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Perbarui' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
