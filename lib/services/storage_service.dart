import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation_model.dart';

class StorageService {
  static const String _key =
      'saved_calculations';

  // ============================================================
  // SAVE
  // ============================================================

  static Future<void> saveCalculation(
    CalculationModel calculation,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final existing =
        prefs.getStringList(_key) ?? [];

    existing.add(
      jsonEncode(
        calculation.toJson(),
      ),
    );

    await prefs.setStringList(
      _key,
      existing,
    );
  }

  // ============================================================
  // GET ALL
  // ============================================================

  static Future<List<CalculationModel>>
      getCalculations() async {
    final prefs =
        await SharedPreferences.getInstance();

    final saved =
        prefs.getStringList(_key) ?? [];

    return saved.map((item) {
      return CalculationModel.fromJson(
        jsonDecode(item),
      );
    }).toList();
  }

  // ============================================================
  // DELETE
  // ============================================================

  static Future<void> deleteCalculation(
    int index,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final saved =
        prefs.getStringList(_key) ?? [];

    if (index >= 0 &&
        index < saved.length) {
      saved.removeAt(index);

      await prefs.setStringList(
        _key,
        saved,
      );
    }
  }

  // ============================================================
  // DELETE ALL
  // ============================================================

  static Future<void> clearAll() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}