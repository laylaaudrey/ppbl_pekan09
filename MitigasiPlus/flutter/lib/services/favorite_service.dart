import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoriteService {
  static const String _favoritesKey = 'favorite_mitigations';

  // Get all favorite IDs
  static Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getString(_favoritesKey);
    if (favoritesJson == null) return [];
    
    try {
      final List<dynamic> favorites = jsonDecode(favoritesJson);
      return favorites.map((e) => e as int).toList();
    } catch (e) {
      return [];
    }
  }

  // Check if item is favorite
  static Future<bool> isFavorite(int id) async {
    final favorites = await getFavorites();
    return favorites.contains(id);
  }

  // Add to favorites
  static Future<bool> addFavorite(int id) async {
    final favorites = await getFavorites();
    if (favorites.contains(id)) return false;
    
    favorites.add(id);
    return await _saveFavorites(favorites);
  }

  // Remove from favorites
  static Future<bool> removeFavorite(int id) async {
    final favorites = await getFavorites();
    if (!favorites.contains(id)) return false;
    
    favorites.remove(id);
    return await _saveFavorites(favorites);
  }

  // Toggle favorite
  static Future<bool> toggleFavorite(int id) async {
    final isFav = await isFavorite(id);
    if (isFav) {
      return await removeFavorite(id);
    } else {
      return await addFavorite(id);
    }
  }

  // Save favorites to SharedPreferences
  static Future<bool> _saveFavorites(List<int> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_favoritesKey, jsonEncode(favorites));
  }
}

