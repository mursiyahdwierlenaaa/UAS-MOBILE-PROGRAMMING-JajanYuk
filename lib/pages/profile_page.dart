import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/meal.dart';
import '../services/favorite_service.dart';
import '../services/profile_service.dart';
import '../services/recipe_service.dart';
import '../widgets/meal_image.dart';
import 'add_recipe_page.dart';
import 'favorite_page.dart';
import 'recipe_detail_page.dart';

class ProfilePage extends StatefulWidget {
  // Dipanggil saat tombol "Tambah resep" ditekan,
  // agar aplikasi berpindah ke tab Tambah.
  final VoidCallback? onAddRecipe;

  const ProfilePage({
    super.key,
    this.onAddRecipe,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Membuka dialog Edit Profil.
  // Controller diatur di dalam _EditProfileDialog,
  // jadi tidak di-dispose di sini.
  Future<void> _editProfile() async {
    final profile = ProfileService.instance;

    // Dialog mengembalikan data baru, atau null jika dibatalkan.
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => _EditProfileDialog(
        initialName: profile.name,
        initialUsername: profile.username.replaceFirst('@', ''),
      ),
    );

    // [BARU] Jika tombol Batal ditekan, tampilkan pesan lalu berhenti.
    if (result == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perubahan profil dibatalkan.'),
          ),
        );
      }
      return;
    }

    await profile.updateProfile(
      name: result['name']!,
      username: result['username']!,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui.'),
        ),
      );
    }
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoritePage(),
      ),
    );
  }

  // Membuka halaman Tambah Resep.
  void _openAddRecipe() {
    if (widget.onAddRecipe != null) {
      // Pindah ke tab Tambah di navigasi bawah.
      widget.onAddRecipe!();
      return;
    }

    // Jika Profil dibuka dari Beranda, buka halaman Tambah Resep baru.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddRecipePage(),
      ),
    );
  }

  // [EDIT] Membuka formulir dalam mode edit untuk resep yang dipilih.
  void _editRecipe(Meal recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecipePage(recipeToEdit: recipe),
      ),
    );
  }

  // Menghapus resep buatan pengguna setelah konfirmasi.
  Future<void> _deleteRecipe(Meal recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          title: const Text(
            'Hapus Resep',
            style: TextStyle(
              color: AppColors.maroon,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Yakin ingin menghapus resep "${recipe.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await RecipeService.instance.deleteRecipe(recipe.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resep berhasil dihapus.'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          title: const Text(
            'Keluar dari Akun',
            style: TextStyle(
              color: AppColors.maroon,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari halaman profil?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fitur akun belum terhubung dengan sistem login.',
          ),
        ),
      );
    }
  }

  Widget _buildStat({
    required String number,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: AppColors.maroon,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.brown,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 4,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFE8DCCF),
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.brown,
              size: 26,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.maroon,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.maroon,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan saat belum ada resep yang dipublikasikan.
  Widget _buildEmptyRecipes() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 26,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E6DA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            'Belum ada resep yang kamu publikasikan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.brown,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          TextButton(
            onPressed: _openAddRecipe,
            child: const Text(
              'Tambah resep pertama',
              style: TextStyle(
                color: AppColors.maroon,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu satu resep buatan pengguna.
  Widget _buildMyRecipeCard(Meal recipe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openUserRecipeDetail(context, recipe),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: MealImage(
                      path: recipe.thumbnail,
                      iconSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.maroon,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${recipe.category} • ${recipe.cookingTime} menit'
                            ' • ${recipe.servings} porsi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.brown,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // [EDIT] Tombol untuk mengedit resep.
                IconButton(
                  tooltip: 'Edit resep',
                  onPressed: () => _editRecipe(recipe),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.brown,
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus resep',
                  onPressed: () => _deleteRecipe(recipe),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.maroon,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      // Halaman Profil merupakan halaman utama.
      // Tidak menggunakan tombol panah kembali.
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profil',
          style: TextStyle(
            color: AppColors.maroon,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Halaman diperbarui otomatis saat favorit,
      // resep buatan pengguna, atau data profil berubah.
      body: AnimatedBuilder(
        animation: Listenable.merge([
          FavoriteService.instance,
          RecipeService.instance,
          ProfileService.instance,
        ]),
        builder: (context, child) {
          final profile = ProfileService.instance;
          final myRecipes = RecipeService.instance.recipes;
          final totalFavorites = FavoriteService.instance.favorites.length;
          final totalCategories =
              myRecipes.map((recipe) => recipe.category).toSet().length;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Foto profil dan identitas.
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: const Color(0xFFF7EDE0),
                        child: CircleAvatar(
                          radius: 49,
                          backgroundColor: AppColors.maroon,
                          child: Text(
                            profile.name.isNotEmpty
                                ? profile.name[0].toUpperCase()
                                : 'M',
                            style: const TextStyle(
                              color: AppColors.cream,
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        profile.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.maroon,
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile.username,
                        style: const TextStyle(
                          color: AppColors.brown,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: _editProfile,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 19,
                        ),
                        label: const Text('Edit Profil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.maroon,
                          side: const BorderSide(
                            color: Color(0xFFD1B2A9),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Statistik pengguna.
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Color(0xFFE8DCCF),
                      ),
                      bottom: BorderSide(
                        color: Color(0xFFE8DCCF),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildStat(
                        number: '${myRecipes.length}',
                        label: 'Resep',
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: const Color(0xFFE8DCCF),
                      ),
                      _buildStat(
                        number: '$totalFavorites',
                        label: 'Disukai',
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: const Color(0xFFE8DCCF),
                      ),
                      _buildStat(
                        number: '$totalCategories',
                        label: 'Kategori',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // Resep buatan pengguna.
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Resep Buatanku',
                        style: TextStyle(
                          color: AppColors.maroon,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (myRecipes.isNotEmpty)
                      TextButton.icon(
                        onPressed: _openAddRecipe,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.maroon,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                if (myRecipes.isEmpty)
                  _buildEmptyRecipes()
                else
                  ...myRecipes.map(_buildMyRecipeCard),

                const SizedBox(height: 30),

                // Menu profil.
                _buildMenu(
                  icon: Icons.favorite_border_rounded,
                  title: 'Resep yang Disukai',
                  onTap: _openFavorites,
                ),
                _buildMenu(
                  icon: Icons.logout_rounded,
                  title: 'Keluar dari Akun',
                  onTap: _logout,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Dialog Edit Profil punya controller sendiri.
// Controller baru di-dispose setelah dialog benar-benar tertutup,
// sehingga tidak terjadi error '_dependents.isEmpty'.
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialName,
    required this.initialUsername,
  });

  final String initialName;
  final String initialUsername;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();

    if (name.isEmpty || username.isEmpty) return;

    Navigator.pop(context, {'name': name, 'username': username});
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      title: const Text(
        'Edit Profil',
        style: TextStyle(
          color: AppColors.maroon,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixText: '@',
              prefixIcon: Icon(Icons.alternate_email),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.maroon,
            foregroundColor: AppColors.cream,
          ),
          onPressed: _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}