import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/text_formatter.dart'; // Asumsi TextFormatter masih dibutuhkan

class NoteList extends StatelessWidget {
  final List<Note> notes;
  final Function(Note) onTap;
  final Function(Note) onDelete;
  final Function(Note, bool) onToggleComplete;

  const NoteList({
    super.key,
    required this.notes,
    required this.onTap,
    required this.onDelete,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_add, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Belum ada catatan',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'Tap + untuk menambah catatan baru',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Menggunakan Padding untuk memberikan jarak dari tepi layar,
    // yang lebih umum untuk tampilan daftar To-Do.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return _buildNoteItem(context, note);
        },
      ),
    );
  }

  Widget _buildNoteItem(BuildContext context, Note note) {
    // Mempertahankan Dismissible untuk fungsionalitas swipe-to-delete
    return Dismissible(
      key: Key(note.id.toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            // Menggunakan konfirmasi dialog yang lebih sederhana untuk swipe
            return AlertDialog(
              title: const Text('Konfirmasi Hapus'),
              content: Text('Hapus catatan "${note.title}" ini?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Hapus'),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        onDelete(note);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Catatan "${note.title}" dihapus')),
        );
      },
      // Mengubah Card menjadi Container dengan dekorasi Border dan padding,
      // mirip dengan item daftar tugas pada gambar.
      child: GestureDetector(
        onTap: () => onTap(note),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            // Menggunakan shadow yang lebih halus, atau tanpa shadow,
            // dan border tipis jika diinginkan, seperti pada gambar.
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
            // Jika Anda ingin border tipis seperti pemisah:
            // border: Border.all(color: Colors.grey.shade200), 
          ),
          child: Row(
            children: [
              // 1. Checkbox
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: note.isCompleted,
                  onChanged: (value) => onToggleComplete(note, value!),
                  activeColor: Colors.purple, // Menggunakan warna yang lebih umum pada desain To-Do
                  checkColor: Colors.white,
                  side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // 2. Title & Indicator (Menggantikan Subtitle)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500, // Sedikit kurang tebal dari sebelumnya
                        fontSize: 16,
                        color: note.isCompleted ? Colors.grey : Colors.black87,
                        decoration: note.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Indikator Ringkas (Menggantikan Deskripsi & Tanggal)
                    Row(
                      children: [
                        // Contoh Indikator Aktivitas (Mirip Ikon panah pada gambar)
                        Icon(Icons.fork_right, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          // Mengasumsikan 4 adalah angka yang cocok untuk representasi
                          '4', 
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        const SizedBox(width: 12),

                        // Contoh Indikator Komentar (Mirip ikon gelembung percakapan pada gambar)
                        Icon(Icons.chat_bubble_outline, size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          // Mengasumsikan 12 adalah angka yang cocok untuk representasi
                          '12', 
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // 3. Label (Tag)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: note.color == '#7048A0' 
                        ? Colors.deepPurple.shade300 
                        : _getColorFromHex(note.color).withOpacity(0.1), // Sesuaikan agar warna label lebih lembut
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: note.color == '#7048A0' 
                        ? Colors.deepPurple.shade300 
                        : _getColorFromHex(note.color).withOpacity(0.3),
                  )
                ),
                child: Text(
                  note.label,
                  style: TextStyle(
                    fontSize: 12,
                    // Warna teks menyesuaikan dengan label, atau hitam/putih kontras
                    color: note.color == '#7048A0' 
                        ? Colors.white
                        : _getColorFromHex(note.color).withOpacity(0.8), 
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Utility Methods (Dipertahankan) ---

  // Metode untuk mengkonversi hex string ke Color
  Color _getColorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return Color(int.parse("0x$hexColor"));
  }

  // Metode untuk format tanggal (Tidak digunakan di tampilan baru, tapi dipertahankan)
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  // Metode untuk menampilkan konfirmasi hapus (Dipertahankan, sedikit disederhanakan)
  void _showDeleteConfirmation(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text(
                'Konfirmasi Hapus',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      note.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Aksi ini tidak dapat dibatalkan.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Batal',
                style: TextStyle(fontSize: 16),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onDelete(note);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.delete, color: Colors.white, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Catatan "${note.title}" dihapus',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Hapus',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // Metode untuk format deskripsi (Tidak digunakan di tampilan baru, tapi dipertahankan)
  List<Widget> _buildFormattedDescription(String description,
      {bool isCompleted = false}) {
     return [
      Text(
        'Deskripsi diaktifkan kembali jika item diklik.',
        style: TextStyle(
          fontSize: 10,
          color: Colors.transparent, // Menyembunyikan teks karena tidak digunakan
        ),
      ),
    ];
  }
}