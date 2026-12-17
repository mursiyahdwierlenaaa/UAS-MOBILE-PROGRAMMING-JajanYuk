
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_colors.dart';
import '../models/meal.dart';
import '../services/recipe_service.dart';

class AddRecipePage extends StatefulWidget {
  // [EDIT] Resep yang ingin diedit.
  // Jika null, halaman berfungsi sebagai Tambah Resep biasa.
  final Meal? recipeToEdit;

  const AddRecipePage({
    super.key,
    this.recipeToEdit,
  });

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  final _durationController = TextEditingController(text: '45');
  final _servingsController = TextEditingController(text: '6');
  final _videoController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  String? _selectedCategory;
  File? _selectedImage;
  bool _isPickingImage = false;

  // Penanda saat resep sedang disimpan.
  bool _isPublishing = false;

  // Bertambah setiap formulir dikosongkan, agar dropdown ikut ter-reset.
  int _formResetCount = 0;

  final List<String> _categories = [
    'Cake',
    'Cookies',
    'Brownies',
    'Pudding',
    'Donat',
    'Roti',
    'Dessert',
    'Minuman',
    'Lainnya',
  ];

  // [EDIT] true jika halaman dibuka untuk mengedit resep.
  bool get _isEditing => widget.recipeToEdit != null;

  @override
  void initState() {
    super.initState();

    // [EDIT] Isi formulir dengan data resep yang akan diedit.
    final recipe = widget.recipeToEdit;
    if (recipe != null) {
      _nameController.text = recipe.name;
      _descriptionController.text = recipe.description;
      _ingredientsController.text = recipe.ingredients
          .map((item) => [item['measure'] ?? '', item['name'] ?? '']
          .where((value) => value.trim().isNotEmpty)
          .join(' '))
          .join('\n');
      _stepsController.text = recipe.instructions;
      _durationController.text = '${recipe.cookingTime}';
      _servingsController.text = '${recipe.servings}';
      _videoController.text = recipe.youtube;

      _selectedCategory =
      _categories.contains(recipe.category) ? recipe.category : null;

      if (recipe.thumbnail.isNotEmpty) {
        _selectedImage = File(recipe.thumbnail);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _durationController.dispose();
    _servingsController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image != null && mounted) {
        setState(() => _selectedImage = File(image.path));
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Foto belum dapat dipilih. Coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.maroon,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _validateForm() {
    if (!_formKey.currentState!.validate()) return false;

    if (_selectedCategory == null) {
      _showMessage('Silakan pilih kategori resep.');
      return false;
    }

    final duration = int.tryParse(_durationController.text.trim());
    final servings = int.tryParse(_servingsController.text.trim());

    if (duration == null || duration <= 0) {
      _showMessage('Durasi harus berupa angka lebih dari 0.');
      return false;
    }

    if (servings == null || servings <= 0) {
      _showMessage('Porsi harus berupa angka lebih dari 0.');
      return false;
    }

    return true;
  }

  void _previewRecipe() {
    if (!_validateForm()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipePreviewPage(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory!,
          ingredients: _ingredientsController.text.trim(),
          steps: _stepsController.text.trim(),
          duration: _durationController.text.trim(),
          servings: _servingsController.text.trim(),
          videoUrl: _videoController.text.trim(),
          image: _selectedImage,
        ),
      ),
    );
  }

  // Menyimpan resep baru, atau menyimpan perubahan jika sedang mengedit.
  Future<void> _publishRecipe() async {
    if (_isPublishing) return;
    if (!_validateForm()) return;

    setState(() => _isPublishing = true);

    // Setiap baris bahan menjadi satu item bahan.
    final ingredients = _ingredientsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => {'name': line, 'measure': ''})
        .toList();

    final recipe = Meal(
      // [EDIT] Saat mengedit, ID lama dipakai lagi agar resepnya diganti.
      id: _isEditing
          ? widget.recipeToEdit!.id
          : 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      thumbnail: _selectedImage?.path ?? '',
      category: _selectedCategory!,
      instructions: _stepsController.text.trim(),
      youtube: _videoController.text.trim(),
      ingredients: ingredients,
      description: _descriptionController.text.trim(),
      cookingTime: int.parse(_durationController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      isUserRecipe: true,
    );

    try {
      // [EDIT] Mode edit: perbarui resep, lalu kembali ke halaman sebelumnya.
      if (_isEditing) {
        final navigator = Navigator.of(context);
        final messenger = ScaffoldMessenger.of(context);

        await RecipeService.instance.updateRecipe(recipe);

        navigator.pop();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Perubahan resep berhasil disimpan.'),
            backgroundColor: AppColors.maroon,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Mode tambah: simpan resep baru.
      await RecipeService.instance.addRecipe(recipe);
      if (!mounted) return;

      _resetForm();
      _showMessage('Resep berhasil dipublikasikan! Cek di halaman Resep.');
    } catch (_) {
      if (mounted) _showMessage('Gagal menyimpan resep. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  // Mengosongkan formulir setelah resep berhasil disimpan.
  void _resetForm() {
    _nameController.clear();
    _descriptionController.clear();
    _ingredientsController.clear();
    _stepsController.clear();
    _videoController.clear();
    _durationController.text = '45';
    _servingsController.text = '6';

    setState(() {
      _selectedCategory = null;
      _selectedImage = null;
      _formResetCount++;
    });
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.brown,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.brown.withValues(alpha: 0.55),
        fontSize: 14,
      ),
      filled: true,
      fillColor: AppColors.cream,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: AppColors.lightBrown.withValues(alpha: 0.6),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: AppColors.lightBrown.withValues(alpha: 0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(
          color: AppColors.maroon,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(
            color: AppColors.brown,
            fontSize: 14,
          ),
          decoration: _inputDecoration(hint),
          validator: requiredField
              ? (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi.';
            }
            return null;
          }
              : null,
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return InkWell(
      onTap: _isPickingImage ? null : _pickImage,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.lightBrown),
        ),
        child: _selectedImage == null
            ? Row(
          children: [
            const SizedBox(width: 18),
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: AppColors.lightBrown.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _isPickingImage
                    ? Icons.hourglass_empty
                    : Icons.camera_alt_outlined,
                color: AppColors.maroon,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unggah foto resep',
                    style: TextStyle(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'JPG atau PNG\nPilih foto dari galeri',
                    style: TextStyle(
                      color: AppColors.brown,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                _selectedImage!,
                fit: BoxFit.cover,
                // [EDIT] Jika foto lama sudah tidak ada di HP,
                // tampilkan ikon sebagai pengganti.
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.lightBrown,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.cake_outlined,
                    color: AppColors.maroon,
                    size: 42,
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () {
                    setState(() => _selectedImage = null);
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.cream,
                  ),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.maroon,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      // [EDIT] Mode edit punya AppBar dengan tombol kembali.
      appBar: _isEditing
          ? AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.maroon,
        elevation: 0,
      )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // [EDIT] Judul menyesuaikan mode.
                Text(
                  _isEditing ? 'Edit Resep' : 'Tambah Resep',
                  style: const TextStyle(
                    color: AppColors.maroon,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isEditing
                      ? 'Perbarui informasi resep buatanmu.'
                      : 'Bagikan kreasi dessert terbaikmu '
                      'dengan komunitas JajanYuk.',
                  style: const TextStyle(
                    color: AppColors.brown,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: AppColors.lightBrown.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brown.withValues(alpha: 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImagePicker(),
                      const SizedBox(height: 24),
                      _buildTextField(
                        label: 'Nama resep',
                        controller: _nameController,
                        hint: 'Contoh: Tiramisu Klasik',
                      ),
                      const SizedBox(height: 22),
                      _buildTextField(
                        label: 'Deskripsi',
                        controller: _descriptionController,
                        hint: 'Ceritakan rasa dan keunikan resep...',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 22),
                      _buildLabel('Kategori'),
                      DropdownButtonFormField<String>(
                        key: ValueKey('kategori_$_formResetCount'),
                        initialValue: _selectedCategory,
                        isExpanded: true,
                        decoration: _inputDecoration('Pilih kategori'),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.brown,
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: AppColors.brown,
                                fontSize: 14,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategory = value);
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Kategori wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      _buildTextField(
                        label: 'Bahan dan jumlah',
                        controller: _ingredientsController,
                        hint: 'Tulis satu bahan per baris\n'
                            '200 g tepung\n'
                            '2 butir telur',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 22),
                      _buildTextField(
                        label: 'Langkah memasak',
                        controller: _stepsController,
                        hint: 'Tulis satu langkah per baris\n'
                            'Panaskan oven...\n'
                            'Campurkan bahan...',
                        maxLines: 5,
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Durasi (menit)',
                              controller: _durationController,
                              hint: '45',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Porsi',
                              controller: _servingsController,
                              hint: '6',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _buildTextField(
                        label: 'Tautan video (opsional)',
                        controller: _videoController,
                        hint: 'YouTube atau TikTok',
                        requiredField: false,
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _previewRecipe,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.maroon,
                                side: const BorderSide(
                                  color: AppColors.maroon,
                                ),
                                minimumSize: const Size(0, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Pratinjau'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 1,
                            child: ElevatedButton(
                              onPressed: _isPublishing ? null : _publishRecipe,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.maroon,
                                foregroundColor: AppColors.cream,
                                elevation: 0,
                                minimumSize: const Size(0, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: _isPublishing
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cream,
                                ),
                              )
                                  : Text(
                                // [EDIT] Teks tombol menyesuaikan mode.
                                _isEditing
                                    ? 'Simpan Perubahan'
                                    : 'Publikasikan',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RecipePreviewPage extends StatelessWidget {
  final String name;
  final String description;
  final String category;
  final String ingredients;
  final String steps;
  final String duration;
  final String servings;
  final String videoUrl;
  final File? image;

  const RecipePreviewPage({
    super.key,
    required this.name,
    required this.description,
    required this.category,
    required this.ingredients,
    required this.steps,
    required this.duration,
    required this.servings,
    required this.videoUrl,
    required this.image,
  });

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.maroon,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content.isEmpty ? '-' : content,
            style: const TextStyle(
              color: AppColors.brown,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Pratinjau Resep'),
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.maroon,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.file(
                image!,
                height: 230,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 18),
          Text(
            name,
            style: const TextStyle(
              color: AppColors.maroon,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$category • $duration menit • $servings porsi',
            style: const TextStyle(color: AppColors.brown),
          ),
          _section('Deskripsi', description),
          _section('Bahan dan jumlah', ingredients),
          _section('Langkah memasak', steps),
          if (videoUrl.isNotEmpty) _section('Tautan video', videoUrl),
        ],
      ),
    );
  }
}