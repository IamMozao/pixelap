import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PixelProject {
  PixelProject({
    required this.id,
    required this.name,
    required this.size,
    required this.cells,
    Set<int>? done,
    DateTime? createdAt,
  })  : done = done ?? <int>{},
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  final int size;
  final List<int> cells;

  final Set<int> done;
  final DateTime createdAt;

  int get total => size * size;

  Map<int, int> get counts {
    final m = <int, int>{};
    for (final c in cells) {
      m[c] = (m[c] ?? 0) + 1;
    }
    return m;
  }

  List<int> get usedColors {
    final c = counts;
    final l = c.keys.toList()..sort((a, b) => c[b]!.compareTo(c[a]!));
    return l;
  }

  Map<int, int> get symbols {
    final u = usedColors;
    return {for (var i = 0; i < u.length; i++) u[i]: i + 1};
  }

  int remaining(int colorIdx) {
    var r = 0;
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] == colorIdx && !done.contains(i)) r++;
    }
    return r;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'size': size,
        'cells': cells,
        'done': done.toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory PixelProject.fromJson(Map<String, dynamic> j) => PixelProject(
        id: j['id'] as String,
        name: j['name'] as String,
        size: j['size'] as int,
        cells: (j['cells'] as List).cast<int>(),
        done: (j['done'] as List).cast<int>().toSet(),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class ProjectStore {
  static const _key = 'projects_v1';

  static Future<List<PixelProject>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final list = <PixelProject>[];
    for (final s in raw) {
      try {
        list.add(PixelProject.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {}
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static Future<void> save(PixelProject p) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final out = <String>[];
    var replaced = false;
    for (final s in raw) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      if (m['id'] == p.id) {
        out.add(jsonEncode(p.toJson()));
        replaced = true;
      } else {
        out.add(s);
      }
    }
    if (!replaced) out.add(jsonEncode(p.toJson()));
    await prefs.setStringList(_key, out);
  }

  static Future<void> delete(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.removeWhere((s) => (jsonDecode(s) as Map<String, dynamic>)['id'] == id);
    await prefs.setStringList(_key, raw);
  }
}
