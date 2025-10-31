import 'package:flutter/material.dart';
import 'dart:io';
import '../models/note.dart';
import '../utils/text_formatter.dart';
import '../database/database_helper.dart';

// Definisi Warna
const Color _darkTextColor = Color(0xFF1F2937); // Darker text for readability
const Color _lightTextColor = Color(0xFF6B7280); // Subdued text
const Color _accentColor = Color(0xFF00BFA5); // Teal Aksen yang Fresh

class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late Note currentNote;
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    currentNote = widget.note;
  }

  // Helper untuk mendapatkan warna dari hex
  Color _getColorFromHex(String hexColor, {double opacity = 1.0}) {
    hexColor = hexColor.replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    int colorValue = int.parse("0x$hexColor");
    return Color(colorValue).withOpacity(opacity);
  }

  Future<void> _toggleChecklist(int lineIndex) async {
    // ... (Logika _toggleChecklist tetap sama)
    try {
      final newDescription = TextFormatter.toggleChecklistAtPosition(
          currentNote.description, lineIndex);

      final updatedNote = Note(
        id: currentNote.id,
        title: currentNote.title,
        description: newDescription,
        createdAt: currentNote.createdAt,
        updatedAt: DateTime.now(),
        // Logic untuk menentukan isCompleted: jika ada checklist yang belum dicentang, maka false
        isCompleted: !newDescription.contains('☐'),
        imagePath: currentNote.imagePath,
        label: currentNote.label,
        color: currentNote.color,
      );

      await _databaseHelper.updateNote(updatedNote);

      setState(() {
        currentNote = updatedNote;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                updatedNote.isCompleted ? '🎉 Catatan Selesai!' : '✅ Checklist diperbarui'),
            backgroundColor: updatedNote.isCompleted ? _accentColor : Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal memperbarui checklist: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteConfirmation() {
    _buildDeleteDialog();
  }

  // Widget baru untuk menampilkan info baris (metadata) - Lebih Ringkas
  Widget _buildMetadataRow({
    required IconData icon,
    required String label,
    required String value,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor ?? _accentColor),
          const SizedBox(width: 10),
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: _lightTextColor,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: _darkTextColor,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteColor = _getColorFromHex(currentNote.color);

    return Scaffold(
      backgroundColor: Colors.white,
      // Menggunakan CustomScrollView agar App Bar tetap ada dan body bisa digulir
      body: CustomScrollView(
        slivers: [
          // Custom AppBar yang lebih bersih dan putih
          SliverAppBar(
            expandedHeight: 0, // Dibuat 0 agar tidak terlalu memakan tempat
            floating: true,
            pinned: true,
            snap: false,
            backgroundColor: Colors.white, // Warna Putih
            foregroundColor: _darkTextColor, // Ikon warna gelap
            elevation: 0.5,
            title: Text(
              currentNote.title,
              style: const TextStyle(
                color: _darkTextColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: _darkTextColor),
              onPressed: () => Navigator.of(context).pop(currentNote),
              tooltip: 'Kembali',
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: _darkTextColor),
                onPressed: () {
                  Navigator.of(context).pop('edit');
                },
                tooltip: 'Edit Catatan',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: _showDeleteConfirmation,
                tooltip: 'Hapus Catatan',
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Body Content
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Label and Status Chip ---
                      Row(
                        children: [
                          // Label Chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: noteColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              currentNote.label,
                              style: TextStyle(
                                color: noteColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Status Chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: currentNote.isCompleted
                                  ? Colors.green.shade50
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  currentNote.isCompleted
                                      ? Icons.check_circle_outline
                                      : Icons.radio_button_unchecked,
                                  color: currentNote.isCompleted
                                      ? Colors.green.shade600
                                      : Colors.grey.shade600,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  currentNote.isCompleted ? 'Selesai' : 'Belum Selesai',
                                  style: TextStyle(
                                    color: currentNote.isCompleted
                                        ? Colors.green.shade700
                                        : Colors.grey.shade700,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // --- Image Section ---
                      if (currentNote.imagePath != null) ...[
                        const SizedBox(height: 24),
                        const Text(
                          'Gambar Lampiran',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _darkTextColor),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16), // Sudut lebih bulat
                          child: Image.file(
                            File(currentNote.imagePath!),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.broken_image,
                                      size: 50,
                                      color: _lightTextColor,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Gambar tidak dapat dimuat',
                                      style: TextStyle(color: _lightTextColor),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),
                      // --- Description Section ---
                      const Text(
                        'Deskripsi Catatan',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _darkTextColor),
                      ),
                      const SizedBox(height: 12),
                      // Menggunakan Interactive Formatted Text
                      ...TextFormatter.buildInteractiveFormattedText(
                        currentNote.description,
                        baseStyle: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: _darkTextColor.withOpacity(0.9), // Sedikit lebih lembut
                          decoration: currentNote.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: _lightTextColor.withOpacity(0.7),
                        ),
                        onChecklistToggle: _toggleChecklist,
                      ),
                      
                      const SizedBox(height: 40),
                      // --- Metadata Section ---
                      const Divider(height: 0, thickness: 1, color: Colors.grey),
                      const SizedBox(height: 24),
                      const Text(
                        'Informasi Catatan',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _darkTextColor),
                      ),
                      const SizedBox(height: 16),
                      _buildMetadataRow(
                        icon: Icons.palette,
                        label: 'Warna',
                        value: currentNote.color,
                        iconColor: noteColor,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Implementation of Delete Dialog (Tetap sama, sudah modern) ---
  void _buildDeleteDialog() {
    // ... (Logika dialog tetap sama)
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text('Hapus Catatan', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda yakin ingin menghapus catatan ini?',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentNote.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _darkTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Aksi ini tidak dapat dibatalkan.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('BATAL', style: TextStyle(color: _lightTextColor)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                try {
                  await _databaseHelper.deleteNote(currentNote.id!);

                  if (mounted) {
                    Navigator.of(context).pop('deleted');
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Gagal menghapus catatan: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('HAPUS', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}