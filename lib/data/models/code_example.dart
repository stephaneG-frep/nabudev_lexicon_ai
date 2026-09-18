class CodeExample {
  const CodeExample({required this.language, required this.code, this.caption});

  factory CodeExample.fromJson(Map<String, dynamic> json) {
    return CodeExample(
      language: json['language'] as String? ?? 'text',
      code: json['code'] as String? ?? '',
      caption: json['caption'] as String?,
    );
  }

  final String language;
  final String code;
  final String? caption;

  Map<String, dynamic> toJson() => {
    'language': language,
    'code': code,
    if (caption != null) 'caption': caption,
  };
}
