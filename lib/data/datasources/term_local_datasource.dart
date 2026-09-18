import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/dev_term.dart';

/// Charge le dataset statique (JSON en assets) en mémoire.
///
/// Le dataset est réparti par catégorie afin de rester maintenable ; cette
/// liste doit rester synchronisée avec `pubspec.yaml` (section assets) et
/// avec `assets/data/terms/`.
class TermLocalDataSource {
  const TermLocalDataSource();

  static const List<String> categoryFiles = [
    'fundamentals',
    'web',
    'mobile',
    'languages',
    'git',
    'database',
    'api',
    'linux',
    'devops',
    'testing',
    'security',
    'ai',
  ];

  Future<List<DevTerm>> loadAll() async {
    final terms = <DevTerm>[];
    for (final category in categoryFiles) {
      final path = 'assets/data/terms/$category.json';
      final raw = await rootBundle.loadString(path);
      final decoded = json.decode(raw) as List<dynamic>;
      terms.addAll(
        decoded.map((e) => DevTerm.fromJson(e as Map<String, dynamic>)),
      );
    }
    return terms;
  }
}
