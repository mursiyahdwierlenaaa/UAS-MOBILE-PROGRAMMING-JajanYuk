
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/meal.dart';
import '../services/favorite_service.dart';
import '../services/meal_service.dart';
import '../services/timer_service.dart';
import 'profile_page.dart';
import 'recipe_detail_page.dart';
import 'recipe_list_page.dart';
import 'timer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealService _mealService = MealService();
  final Random _random = Random();

  // Data Beranda yang diambil otomatis dari TheMealDB API.
  List<Meal> _allDesserts = [];
  Meal? _featured;
  Meal? _featuredDetail;
  List<Meal> _recommendations = [];

  bool _isLoading = true;
  String? _errorMessage;

  // Ikon untuk setiap kategori dessert.
  static const Map<String, IconData> _categoryIcons = {
    'Cake': Icons.cake_outlined,
    'Cookies': Icons.cookie_outlined,
    'Donut': Icons.donut_large_rounded,
    'Pudding': Icons.icecream_outlined,
    'Brownies': Icons.bakery_dining_outlined,
  };

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  // Mengambil daftar dessert dari API, lalu memilih resep secara acak.
  Future<void> _loadHomeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final desserts = await _mealService.fetchDesserts();
      if (!mounted) return;

      if (desserts.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Belum ada resep dari API.';
        });
        return;
      }

      _allDesserts = desserts;
      await _pickRandomRecipes();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Resep gagal dimuat. Periksa koneksi internet.';
      });
    }
  }

  // Mengacak resep unggulan dan rekomendasi tanpa mengambil ulang daftar.
  Future<void> _pickRandomRecipes() async {
    if (_allDesserts.isEmpty) return;

    final shuffled = List<Meal>.from(_allDesserts)..shuffle(_random);
    final featured = shuffled.first;

    setState(() {
      _featured = featured;
      _featuredDetail = null;
      _recommendations = shuffled.skip(1).take(6).toList();
      _isLoading = false;
      _errorMessage = null;
    });

    // Detail resep unggulan diambil untuk menampilkan jumlah bahan.
    try {
      final detail = await _mealService.fetchMealDetails(featured.id);
      if (!mounted || _featured?.id != featured.id) return;
      setState(() => _featuredDetail = detail);
    } catch (_) {
      // Jika gagal, kartu tetap tampil tanpa informasi tambahan.
    }
  }

  int _countCategory(String category) {
    return _allDesserts.where((meal) => meal.matchesCategory(category)).length;
  }

  // Menentukan label kategori untuk kartu resep.
  String _categoryLabel(Meal meal) {
    for (final category in Meal.subCategories) {
      if (meal.matchesCategory(category)) return category;
    }
    return 'Dessert';
  }

  void _openRecipeList({String category = 'All'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeListPage(initialCategory: category),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilePage(),
      ),
    );
  }

  Future<void> _toggleFavorite(Meal meal) async {
    final wasFavorite = FavoriteService.instance.isFavorite(meal.id);
    await FavoriteService.instance.toggleFavorite(meal);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? 'Resep dihapus dari Favorit'
                : 'Resep ditambahkan ke Favorit',
          ),
          backgroundColor: AppColors.maroon,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.maroon,
          onRefresh: _loadHomeData,
          child: ListView(
            key: const PageStorageKey('jajanyuk_home'),
            primary: true,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildGreeting(),
              const SizedBox(height: 24),
              _buildSearchBar(),
              const SizedBox(height: 30),
              if (_isLoading)
                _buildLoading()
              else if (_errorMessage != null)
                _buildError()
              else ...[
                _buildFeaturedRecipe(),
                const SizedBox(height: 30),
                _buildSectionHeader(
                  title: 'Kategori Pilihan',
                  action: 'Lihat semua',
                  onTap: _openRecipeList,
                ),
                const SizedBox(height: 12),
                _buildCategories(),
                const SizedBox(height: 28),
                _buildSectionHeader(
                  title: 'Rekomendasi Untukmu',
                  action: 'Acak lagi',
                  onTap: _pickRandomRecipes,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Berganti otomatis setiap kali dibuka',
                  style: TextStyle(
                    color: AppColors.brown,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                _buildRecommendations(),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Header aplikasi.
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.maroon,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.cake_outlined,
            color: AppColors.cream,
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'JajanYuk',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.maroon,
                ),
              ),
              Text(
                'Resep manis, momen hangat',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.brown,
                ),
              ),
            ],
          ),
        ),
        // Lonceng membuka Timer Masak.
        // Titik merah muncul saat timer sedang berjalan.
        AnimatedBuilder(
          animation: TimerService.instance,
          builder: (context, _) {
            final isRunning = TimerService.instance.isRunning;

            return IconButton(
              tooltip: 'Timer Masak',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TimerPage(),
                  ),
                );
              },
              icon: Badge(
                isLabelVisible: isRunning,
                smallSize: 9,
                backgroundColor: Colors.red,
                child: Icon(
                  isRunning
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: AppColors.brown,
                  size: 25,
                ),
              ),
            );
          },
        ),
        GestureDetector(
          onTap: _openProfile,
          child: const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.brown,
            child: Text(
              'M',
              style: TextStyle(
                color: AppColors.cream,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Sapaan pengguna.
  Widget _buildGreeting() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HALO, MURSIYAH',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.4,
            color: AppColors.maroon,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Mau bikin dessert apa\nhari ini?',
          style: TextStyle(
            fontSize: 30,
            height: 1.2,
            color: AppColors.brown,
          ),
        ),
      ],
    );
  }

  // Kolom pencarian, membuka halaman Resep.
  Widget _buildSearchBar() {
    return Material(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: _openRecipeList,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.lightBrown),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.brown),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Cari cake, cookies, pudding...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.brown,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.maroon,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.cream,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan saat data sedang dimuat.
  Widget _buildLoading() {
    return const SizedBox(
      height: 250,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.maroon),
            SizedBox(height: 12),
            Text(
              'Memuat resep dari TheMealDB...',
              style: TextStyle(color: AppColors.brown, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan saat data gagal dimuat.
  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.lightBrown.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppColors.maroon,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.brown),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _loadHomeData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.maroon,
              foregroundColor: AppColors.cream,
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  // Resep unggulan yang dipilih acak dari API.
  Widget _buildFeaturedRecipe() {
    final featured = _featured!;
    final detail = _featuredDetail;
    final info = detail == null
        ? 'Memuat informasi resep...'
        : '${detail.ingredients.length} bahan'
            '${detail.youtube.isNotEmpty ? ' • ada video' : ''}';

    return Container(
      height: 250,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.lightBrown.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 2, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'RESEP HARI INI',
                          style: TextStyle(
                            color: AppColors.maroon,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Acak resep',
                          onPressed: _pickRandomRecipes,
                          icon: const Icon(
                            Icons.shuffle_rounded,
                            color: AppColors.maroon,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    featured.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.maroon,
                      fontSize: 22,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    info,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.brown,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        openRecipeDetailById(context, featured.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: AppColors.cream,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Lihat Resep'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ClipOval(
                child: Image.network(
                  featured.thumbnail,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.lightBrown,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.cake_rounded,
                        color: AppColors.maroon,
                        size: 54,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Judul bagian dan tombol aksi.
  Widget _buildSectionHeader({
    required String title,
    required String action,
    required VoidCallback onTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.maroon,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.maroon,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          child: Text(
            action,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  // Daftar kategori beserta jumlah resep dari API.
  Widget _buildCategories() {
    return SizedBox(
      height: 132,
      child: ListView(
        primary: false,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: Meal.subCategories.map((category) {
          return _CategoryCard(
            icon: _categoryIcons[category] ?? Icons.cake_outlined,
            title: category,
            subtitle: '${_countCategory(category)} resep',
            onTap: () => _openRecipeList(category: category),
          );
        }).toList(),
      ),
    );
  }

  // Daftar rekomendasi resep acak dari API.
  Widget _buildRecommendations() {
    return SizedBox(
      height: 222,
      child: ListView(
        primary: false,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: _recommendations.map((meal) {
          return _RecipeCard(
            meal: meal,
            category: _categoryLabel(meal),
            onTap: () => openRecipeDetailById(context, meal.id),
            onFavorite: () => _toggleFavorite(meal),
          );
        }).toList(),
      ),
    );
  }
}

// Kartu kategori.
class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 94,
      margin: const EdgeInsets.only(right: 12, bottom: 5),
      child: Material(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.lightBrown.withValues(alpha: 0.75),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brown.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightBrown.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(icon, color: AppColors.maroon, size: 23),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.brown,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  style: TextStyle(
                    color: AppColors.brown.withValues(alpha: 0.75),
                    fontSize: 10,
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

// Kartu rekomendasi resep.
class _RecipeCard extends StatelessWidget {
  final Meal meal;
  final String category;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const _RecipeCard({
    required this.meal,
    required this.category,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12, bottom: 5),
      child: Material(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.lightBrown.withValues(alpha: 0.55),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brown.withValues(alpha: 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 128,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        meal.thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.lightBrown,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.cake_outlined,
                              color: AppColors.maroon,
                              size: 38,
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 9,
                        left: 9,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 100),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.maroon,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: AnimatedBuilder(
                          animation: FavoriteService.instance,
                          builder: (context, _) {
                            final isFavorite =
                                FavoriteService.instance.isFavorite(meal.id);
                            return Material(
                              color: AppColors.cream,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: onFavorite,
                                child: SizedBox(
                                  width: 34,
                                  height: 34,
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 19,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.brown,
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        const Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              color: AppColors.brown,
                              size: 14,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Lihat resep',
                              style: TextStyle(
                                color: AppColors.brown,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
