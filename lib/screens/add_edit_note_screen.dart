import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // Digunakan untuk File
import '../models/note.dart';
import '../utils/text_formatter.dart';

// Definisi Warna Aksen Baru (Teal/Ungu)
const Color _accentColor = Color(0xFF007BFF);
const Color _primaryTextColor = Color(0xFF1E1E1E);
const Color _secondaryTextColor = Color(0xFF6B7280);

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedLabel = 'Umum';
  String _selectedColor = '#2196F3';
  String? _imagePath;
  String _previousText = '';

  final List<String> _labels = [
    'Umum',
    'Pekerjaan',
    'Pribadi',
    'Belanja',
    'Kesehatan'
  ];
  final Map<String, Color> _colors = {
    '#00BFA5': Color(0xFF00BFA5), // Teal
    '#2196F3': Colors.blue,
    '#FF9800': Colors.orange,
    '#4CAF50': Colors.green,
    '#9C27B0': Colors.purple,
    '#F44336': Colors.red,
  };

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _descriptionController.text = widget.note!.description;
      _selectedLabel = widget.note!.label;
      _selectedColor = widget.note!.color;
      _imagePath = widget.note!.imagePath;
    }
    _previousText = _descriptionController.text;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _imagePath = pickedFile.path;
        });
        print('🖼️ Image selected: $_imagePath');
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      _showError('Gagal memilih gambar');
    }
  }

  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
    print('🖼️ Image removed');
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final result = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'label': _selectedLabel,
        'color': _selectedColor,
        'imagePath': _imagePath,
      };

      print('💾 Saving note data:');
      print('  Title: ${result['title']}');
      print('  Description: ${result['description']}');
      print('  Label: ${result['label']}');
      print('  Color: ${result['color']}');
      print('  Image: ${result['imagePath']}');

      Navigator.of(context).pop(result);
    }
  }

  // Formatting methods
  void _addChecklistItem(bool checked) {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;

    final newText = TextFormatter.addChecklistItem(currentText, cursorPosition,
        checked: checked);

    _descriptionController.text = newText;

    // Set cursor position after the new checklist item
    final newCursorPosition = TextFormatter.getNewCursorPosition(
        currentText, newText, cursorPosition);
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: newCursorPosition));
  }

  void _addNumberedItem() {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;

    final newText = TextFormatter.addNumberedItem(currentText, cursorPosition);

    _descriptionController.text = newText;

    // Set cursor position after the new numbered item
    final newCursorPosition = TextFormatter.getNewCursorPosition(
        currentText, newText, cursorPosition);
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: newCursorPosition));
  }

  void _toggleChecklistItem() {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;

    final newText =
        TextFormatter.toggleChecklistAtCursor(currentText, cursorPosition);

    _descriptionController.text = newText;

    // Maintain cursor position
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: cursorPosition));
  }

  Widget _buildFormatButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    required bool isSelected,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? _accentColor.withOpacity(0.1) : Colors.white,
            border: Border.all(
                color: isSelected ? _accentColor : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isSelected ? _accentColor : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  void _handleTextChange(String newValue) {
    // Check jika ada enter yang baru ditambahkan
    if (newValue.length > _previousText.length &&
        newValue.contains('\n') &&
        newValue.endsWith('\n')) {
      final cursorPosition = _descriptionController.selection.baseOffset;

      // Handle auto-continuation untuk numbered list dan checklist
      final result = TextFormatter.handleEnterPress(newValue, cursorPosition);

      if (result['shouldUpdate'] == true) {
        final newText = result['newText'] as String;
        final newCursorPos = result['newCursorPosition'] as int;

        _descriptionController.text = newText;
        _descriptionController.selection =
            TextSelection.fromPosition(TextPosition(offset: newCursorPos));

        _previousText = newText;
        return;
      }
    }

    _previousText = newValue;
  }

  // Widget baru untuk menampilkan tombol warna (Color Selector Chips)
  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Warna Catatan',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _primaryTextColor),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10.0,
          runSpacing: 10.0,
          children: _colors.entries.map((entry) {
            final isSelected = entry.key == _selectedColor;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = entry.key;
                });
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: entry.value,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: _primaryTextColor, width: 3.0)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          )
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 20,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Catatan' : 'Tambah Catatan Baru',
          style: const TextStyle(
            color: _primaryTextColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, // AppBar tanpa bayangan
        foregroundColor: _primaryTextColor,
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: _accentColor, size: 28),
            onPressed: _saveNote,
            tooltip: 'Simpan',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title Field (Clean Look)
              TextFormField(
                controller: _titleController,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'Judul Catatan...',
                  border: InputBorder.none, // Menghilangkan border
                  contentPadding: EdgeInsets.zero,
                  labelText: 'Judul',
                  labelStyle: TextStyle(
                    fontSize: 16,
                    color: _secondaryTextColor,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description Field with Formatting Toolbar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Formatting Toolbar
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: Colors.grey.shade200, width: 1.0),
                      ),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFormatButton(
                            icon: Icons.check_box_outline_blank,
                            tooltip: 'Tambah Checklist',
                            onPressed: () => _addChecklistItem(false),
                            isSelected: false,
                          ),
                          const SizedBox(width: 8),
                          _buildFormatButton(
                            icon: Icons.check_box,
                            tooltip: 'Tambah Checklist Tercentang',
                            onPressed: () => _addChecklistItem(true),
                            isSelected: false,
                          ),
                          const SizedBox(width: 8),
                          _buildFormatButton(
                            icon: Icons.format_list_numbered,
                            tooltip: 'Tambah Numbered List',
                            onPressed: _addNumberedItem,
                            isSelected: false,
                          ),
                          const SizedBox(width: 8),
                          _buildFormatButton(
                            icon: Icons.toggle_on,
                            tooltip: 'Toggle Checklist',
                            onPressed: _toggleChecklistItem,
                            isSelected: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description TextFormField
                  TextFormField(
                    controller: _descriptionController,
                    onChanged: _handleTextChange,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                    decoration: InputDecoration(
                      hintText:
                          'Tuliskan catatan, daftar, atau ide Anda di sini...',
                      border: InputBorder.none, // Menghilangkan border
                      contentPadding: EdgeInsets.zero,
                      alignLabelWithHint: true,
                      hintStyle: TextStyle(
                          color: _secondaryTextColor.withOpacity(0.7)),
                    ),
                    maxLines: null, // Allow multiline
                    minLines: 8, // Set minimum lines for better visual
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Deskripsi tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Image Picker Section (More modern card style)
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lampirkan Gambar',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _primaryTextColor),
                    ),
                    const SizedBox(height: 12),
                    if (_imagePath != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_imagePath!),
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.white),
                                onPressed: _removeImage,
                                tooltip: 'Hapus Gambar',
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      OutlinedButton.icon(
                        icon: const Icon(Icons.photo_library,
                            color: _accentColor),
                        label: const Text(
                          'Pilih Gambar dari Gallery',
                          style: TextStyle(color: _accentColor),
                        ),
                        onPressed: _pickImage,
                        style: OutlinedButton.styleFrom(
                          side:
                              const BorderSide(color: _accentColor, width: 1.5),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Label Selection (Chip Style)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Label/Kategori',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _primaryTextColor),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: _labels.map((label) {
                      final isSelected = label == _selectedLabel;
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: _accentColor,
                        backgroundColor: Colors.grey.shade200,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : _primaryTextColor,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedLabel = label;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Color Selection (Color Chips)
              _buildColorSelector(),

              const SizedBox(height: 40),

              // Save Button (Full Width, Aksen Color)
              ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  isEditing ? 'PERBARUI CATATAN' : 'SIMPAN CATATAN',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
