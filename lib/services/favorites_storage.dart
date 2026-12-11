
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';

  // Load saved favorite meal IDs
  static Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(_key) ?? [];

    return favorites.toSet();
  }

  // Save favorite meal IDs
  static Future<void> saveFavorites(Set<String> favoriteIds) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_key, favoriteIds.toList());
  }

  // Add a favorite meal
  static Future<void> addFavorite(String mealId) async {
    final favorites = await loadFavorites();

    favorites.add(mealId);

    await saveFavorites(favorites);
  }

  // Remove a favorite meal
  static Future<void> removeFavorite(String mealId) async {
    final favorites = await loadFavorites();

    favorites.remove(mealId);

    await saveFavorites(favorites);
  }

  // Check if a meal is already favorite
  static Future<bool> isFavorite(String mealId) async {
    final favorites = await loadFavorites();

    return favorites.contains(mealId);
  }
}
