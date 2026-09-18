import 'code_example.dart';
import 'difficulty_level.dart';

class DevTerm {
  const DevTerm({
    required this.id,
    required this.name,
    this.acronym,
    required this.category,
    required this.subcategory,
    required this.level,
    required this.shortDefinition,
    required this.simpleExplanation,
    required this.technicalExplanation,
    this.analogy,
    this.whatFor,
    this.whereEncountered,
    this.examples = const [],
    this.technologies = const [],
    this.relatedTerms = const [],
    this.tags = const [],
    this.codeExamples = const [],
    this.commonConfusions = const [],
  });

  factory DevTerm.fromJson(Map<String, dynamic> json) {
    return DevTerm(
      id: json['id'] as String,
      name: json['name'] as String,
      acronym: json['acronym'] as String?,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String? ?? '',
      level: DifficultyLevel.fromKey(json['level'] as String? ?? 'beginner'),
      shortDefinition: json['shortDefinition'] as String? ?? '',
      simpleExplanation: json['simpleExplanation'] as String? ?? '',
      technicalExplanation: json['technicalExplanation'] as String? ?? '',
      analogy: json['analogy'] as String?,
      whatFor: json['whatFor'] as String?,
      whereEncountered: json['whereEncountered'] as String?,
      examples: (json['examples'] as List?)?.cast<String>() ?? const [],
      technologies: (json['technologies'] as List?)?.cast<String>() ?? const [],
      relatedTerms: (json['relatedTerms'] as List?)?.cast<String>() ?? const [],
      tags: (json['tags'] as List?)?.cast<String>() ?? const [],
      codeExamples: (json['codeExamples'] as List? ?? const [])
          .map((e) => CodeExample.fromJson(e as Map<String, dynamic>))
          .toList(),
      commonConfusions:
          (json['commonConfusions'] as List?)?.cast<String>() ?? const [],
    );
  }

  final String id;
  final String name;
  final String? acronym;
  final String category;
  final String subcategory;
  final DifficultyLevel level;

  final String shortDefinition;
  final String simpleExplanation;
  final String technicalExplanation;
  final String? analogy;
  final String? whatFor;
  final String? whereEncountered;

  final List<String> examples;
  final List<String> technologies;
  final List<String> relatedTerms;
  final List<String> tags;

  final List<CodeExample> codeExamples;
  final List<String> commonConfusions;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (acronym != null) 'acronym': acronym,
    'category': category,
    'subcategory': subcategory,
    'level': level.key,
    'shortDefinition': shortDefinition,
    'simpleExplanation': simpleExplanation,
    'technicalExplanation': technicalExplanation,
    if (analogy != null) 'analogy': analogy,
    if (whatFor != null) 'whatFor': whatFor,
    if (whereEncountered != null) 'whereEncountered': whereEncountered,
    'examples': examples,
    'technologies': technologies,
    'relatedTerms': relatedTerms,
    'tags': tags,
    'codeExamples': codeExamples.map((e) => e.toJson()).toList(),
    'commonConfusions': commonConfusions,
  };
}
