class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String instructions;
  final String youtube;
  final List<Map<String, String>> ingredients;

  // Data tambahan untuk resep buatan pengguna.
  final String description;
  final int cookingTime; // dalam menit
  final int servings;
  final bool isUserRecipe;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = 'Dessert',
    this.instructions = '',
    this.youtube = '',
    this.ingredients = const [],
    this.description = '',
    this.cookingTime = 0,
    this.servings = 0,
    this.isUserRecipe = false,
  });

  // Memecah instruksi menjadi daftar langkah (satu langkah per baris).
  List<String> get steps => instructions
      .split(RegExp(r'\r?\n+'))
      .map((step) => step.trim())
      .where((step) => step.isNotEmpty)
      .toList();

  // Kategori turunan dessert yang dipakai di Beranda dan halaman Resep.
  static const List<String> subCategories = [
    'Cake',
    'Cookies',
    'Donut',
    'Pudding',
    'Brownies',
  ];

  // Mengecek apakah resep termasuk kategori tertentu.
  bool matchesCategory(String selectedCategory) {
    final lowerName = name.toLowerCase();

    // Resep buatan pengguna dicek dari kategori yang dipilih di formulir.
    if (isUserRecipe) {
      final userCategory = category == 'Donat' ? 'Donut' : category;
      if (userCategory == selectedCategory) return true;
    }

    switch (selectedCategory) {
      case 'Cake':
        return lowerName.contains('cake');
      case 'Cookies':
        return lowerName.contains('cookie') || lowerName.contains('biscuit');
      case 'Donut':
        return lowerName.contains('donut') || lowerName.contains('doughnut');
      case 'Pudding':
        return lowerName.contains('pudding');
      case 'Brownies':
        return lowerName.contains('brownie');
      default:
        return true;
    }
  }

  // Data daftar resep dari API (filter.php).
  factory Meal.fromListJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Resep tanpa nama',
      thumbnail: json['strMealThumb']?.toString() ?? '',
    );
  }

  // Data detail resep dari API (lookup.php).
  factory Meal.fromDetailJson(Map<String, dynamic> json) {
    final List<Map<String, String>> ingredientList = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient =
          json['strIngredient$i']?.toString().trim() ?? '';
      final measure =
          json['strMeasure$i']?.toString().trim() ?? '';

      if (ingredient.isNotEmpty) {
        ingredientList.add({
          'name': ingredient,
          'measure': measure,
        });
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Resep tanpa nama',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? 'Dessert',
      instructions: json['strInstructions']?.toString() ?? '',
      youtube: json['strYoutube']?.toString() ?? '',
      ingredients: ingredientList,
    );
  }

  // Mengubah resep menjadi Map agar bisa disimpan di SharedPreferences.
  Map<String, dynamic> toStorageJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'category': category,
      'instructions': instructions,
      'youtube': youtube,
      'ingredients': ingredients,
      'description': description,
      'cookingTime': cookingTime,
      'servings': servings,
    };
  }

  // Membaca kembali resep buatan pengguna dari penyimpanan lokal.
  factory Meal.fromStorageJson(Map<String, dynamic> json) {
    final rawIngredients = json['ingredients'] as List? ?? [];

    return Meal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Resep tanpa nama',
      thumbnail: json['thumbnail']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Dessert',
      instructions: json['instructions']?.toString() ?? '',
      youtube: json['youtube']?.toString() ?? '',
      ingredients: rawIngredients
          .map((item) => Map<String, String>.from(item as Map))
          .toList(),
      description: json['description']?.toString() ?? '',
      cookingTime: (json['cookingTime'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 0,
      isUserRecipe: true,
    );
  }
}