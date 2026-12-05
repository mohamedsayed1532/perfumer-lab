import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AccordIngredient {
  final String materialId;
  final String materialName;
  final double ppt;
  final double dilutionPercent;

  const AccordIngredient({
    required this.materialId,
    required this.materialName,
    required this.ppt,
    required this.dilutionPercent,
  });

  Map<String, dynamic> toJson() => {
        'materialId': materialId,
        'materialName': materialName,
        'ppt': ppt,
        'dilutionPercent': dilutionPercent,
      };

  factory AccordIngredient.fromJson(Map<String, dynamic> json) {
    return AccordIngredient(
      materialId: json['materialId'] as String? ?? '',
      materialName: json['materialName'] as String? ?? '',
      ppt: (json['ppt'] as num?)?.toDouble() ?? 0.0,
      dilutionPercent: (json['dilutionPercent'] as num?)?.toDouble() ?? 100.0,
    );
  }
}

class SavedAccord {
  final String id;
  final String name;
  final String? linkedMaterialId;
  final List<AccordIngredient> ingredients;

  const SavedAccord({
    required this.id,
    required this.name,
    this.linkedMaterialId,
    required this.ingredients,
  });

  double get totalPpt =>
      ingredients.fold<double>(0.0, (sum, i) => sum + i.ppt);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'linkedMaterialId': linkedMaterialId,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
      };

  factory SavedAccord.fromJson(Map<String, dynamic> json) {
    final raw = json['ingredients'] as List<dynamic>? ?? const [];
    return SavedAccord(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      linkedMaterialId: json['linkedMaterialId'] as String?,
      ingredients: raw
          .whereType<Map>()
          .map((e) => AccordIngredient.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class AccordsNotifier extends Notifier<List<SavedAccord>> {
  @override
  List<SavedAccord> build() {
    Future.microtask(_load);
    return const [];
  }

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'accords.json'));
  }

  Future<void> _load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is List) {
        state = decoded
            .whereType<Map>()
            .map((e) => SavedAccord.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
  }

  Future<void> _persist(List<SavedAccord> next) async {
    try {
      final f = await _file();
      await f.writeAsString(jsonEncode(next.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> saveAccord(SavedAccord accord) async {
    final next = [
      accord,
      ...state.where((a) => a.id != accord.id),
    ];
    state = next;
    await _persist(next);
  }

  Future<void> deleteAccord(String id) async {
    final next = state.where((a) => a.id != id).toList();
    state = next;
    await _persist(next);
  }
}

final accordsProvider = NotifierProvider<AccordsNotifier, List<SavedAccord>>(
  AccordsNotifier.new,
);
