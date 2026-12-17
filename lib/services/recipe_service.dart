import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class RecipeService extends ChangeNotifier {
  RecipeService._();

  static final RecipeService instance = RecipeService._();

  static const String _storageKey = 'jajanyuk_user_recipes';

  final List<Meal> _recipes = [];

  List<Meal> get recipes => List.unmodifiable(_recipes);

  // Memuat resep buatan pengguna dari penyimpanan lokal.
  Future<void> loadRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    _recipes.clear();

    if (savedData != null) {
      try {
        final List<dynamic> decoded = jsonDecode(savedData);
        for (final item in decoded) {
          _recipes.add(
            Meal.fromStorageJson(Map<String, dynamic>.from(item)),
          );
        }
      } catch (_) {
        _recipes.clear();
      }
    }

    notifyListeners();
  }

  // Menambahkan resep baru (ditaruh paling atas).
  Future<void> addRecipe(Meal recipe) async {
    _recipes.insert(0, recipe);
    await _saveRecipes();
  }

  // [EDIT] Mengganti resep lama dengan versi yang sudah diedit.
  // Resep dicari berdasarkan ID, jadi posisinya di daftar tetap sama.
  Future<void> updateRecipe(Meal updatedRecipe) async {
    final index =
    _recipes.indexWhere((recipe) => recipe.id == updatedRecipe.id);

    if (index == -1) return;

    _recipes[index] = updatedRecipe;
    await _saveRecipes();
  }

  // Menghapus resep (dipakai di halaman Profil).
  Future<void> deleteRecipe(String id) async {
    _recipes.removeWhere((recipe) => recipe.id == id);
    await _saveRecipes();
  }

  Future<void> _saveRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _recipes.map((recipe) => recipe.toStorageJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(data));
    notifyListeners();
  }
}