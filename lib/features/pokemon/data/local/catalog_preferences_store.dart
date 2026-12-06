import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/catalog_preferences.dart';

class CatalogPreferencesStore {
  static const String _storageKey = 'pokedex.catalog.preferences.v1';

  final SharedPreferencesAsync _preferences;

  CatalogPreferencesStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  Future<CatalogPreferences> load() async {
    try {
      final stored = await _preferences.getString(_storageKey);

      if (stored == null || stored.isEmpty) {
        return const CatalogPreferences();
      }

      final decoded = jsonDecode(stored);

      if (decoded is! Map<String, dynamic>) {
        return const CatalogPreferences();
      }

      return CatalogPreferences.fromJson(decoded);
    } catch (_) {
      // Un dato antiguo o dañado no debe impedir
      // abrir el catálogo.
      return const CatalogPreferences();
    }
  }

  Future<void> save(CatalogPreferences preferences) async {
    final encoded = jsonEncode(preferences.toJson());

    await _preferences.setString(_storageKey, encoded);
  }
}
