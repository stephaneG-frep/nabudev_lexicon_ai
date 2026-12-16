import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

/// Affiche un texte Markdown, notamment les réponses de l'IA.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final codeBackground = theme.colorScheme.surfaceContainerHighest;
    return MarkdownBody(
      data: data,
      // Une image distante serait téléchargée sans l'accord de l'utilisateur :
      // on n'affiche que sa description.
      imageBuilder: (uri, title, alt) => Text(alt ?? ''),
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        code: theme.textTheme.bodyMedium?.copyWith(
          fontFamily: 'monospace',
          fontSize: 13,
          backgroundColor: codeBackground,
        ),
        codeblockDecoration: BoxDecoration(
          color: codeBackground,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
