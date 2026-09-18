import 'package:flutter/material.dart';

class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.label,
    required this.emoji,
    required this.colorStart,
    required this.colorEnd,
  });

  final String id;
  final String label;
  final String emoji;
  final Color colorStart;
  final Color colorEnd;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [colorStart, colorEnd],
  );
}

/// Palette par domaine, telle que définie dans le cahier des charges :
/// Flutter -> bleu/cyan, Web -> violet/rose, DevOps -> orange,
/// Git -> orange/rouge, Database -> vert/turquoise, Cyber -> rouge/magenta,
/// IA -> violet/bleu électrique, Linux -> ambre.
const List<CategoryInfo> kCategories = [
  CategoryInfo(
    id: 'fundamentals',
    label: 'Fondamentaux',
    emoji: '🧱',
    colorStart: Color(0xFF6366F1),
    colorEnd: Color(0xFF818CF8),
  ),
  CategoryInfo(
    id: 'web',
    label: 'Web',
    emoji: '🌐',
    colorStart: Color(0xFF9333EA),
    colorEnd: Color(0xFFEC4899),
  ),
  CategoryInfo(
    id: 'mobile',
    label: 'Mobile & Flutter',
    emoji: '📱',
    colorStart: Color(0xFF2563EB),
    colorEnd: Color(0xFF22D3EE),
  ),
  CategoryInfo(
    id: 'languages',
    label: 'Langages',
    emoji: '🧑‍💻',
    colorStart: Color(0xFF0D9488),
    colorEnd: Color(0xFF2DD4BF),
  ),
  CategoryInfo(
    id: 'git',
    label: 'Git & versioning',
    emoji: '🔀',
    colorStart: Color(0xFFEA580C),
    colorEnd: Color(0xFFDC2626),
  ),
  CategoryInfo(
    id: 'database',
    label: 'Bases de données',
    emoji: '🗄️',
    colorStart: Color(0xFF059669),
    colorEnd: Color(0xFF14B8A6),
  ),
  CategoryInfo(
    id: 'api',
    label: 'API & réseau',
    emoji: '🔌',
    colorStart: Color(0xFF0284C7),
    colorEnd: Color(0xFF38BDF8),
  ),
  CategoryInfo(
    id: 'linux',
    label: 'Linux & système',
    emoji: '🐧',
    colorStart: Color(0xFFB45309),
    colorEnd: Color(0xFFD97706),
  ),
  CategoryInfo(
    id: 'devops',
    label: 'DevOps',
    emoji: '⚙️',
    colorStart: Color(0xFFEA580C),
    colorEnd: Color(0xFFF59E0B),
  ),
  CategoryInfo(
    id: 'testing',
    label: 'Tests',
    emoji: '🧪',
    colorStart: Color(0xFF65A30D),
    colorEnd: Color(0xFFA3E635),
  ),
  CategoryInfo(
    id: 'security',
    label: 'Cybersécurité',
    emoji: '🛡️',
    colorStart: Color(0xFFDC2626),
    colorEnd: Color(0xFFD946EF),
  ),
  CategoryInfo(
    id: 'ai',
    label: 'Intelligence artificielle',
    emoji: '🤖',
    colorStart: Color(0xFF7C3AED),
    colorEnd: Color(0xFF3B82F6),
  ),
];

CategoryInfo categoryById(String id) {
  return kCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kCategories.first,
  );
}
