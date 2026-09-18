import 'package:flutter/material.dart';

import '../../data/models/dev_term.dart';

/// Ouvre une feuille de recherche modale et retourne l'id du terme choisi,
/// ou `null` si l'utilisateur annule.
Future<String?> showTermPickerSheet(BuildContext context, List<DevTerm> terms) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _TermPickerSheet(allTerms: terms),
  );
}

class _TermPickerSheet extends StatefulWidget {
  const _TermPickerSheet({required this.allTerms});

  final List<DevTerm> allTerms;

  @override
  State<_TermPickerSheet> createState() => _TermPickerSheetState();
}

class _TermPickerSheetState extends State<_TermPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _query.trim().isEmpty
        ? widget.allTerms
        : widget.allTerms
              .where((t) => t.name.toLowerCase().contains(_query.toLowerCase()))
              .toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Chercher un terme...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final term = filtered[index];
                    return ListTile(
                      title: Text(term.name),
                      subtitle: Text(
                        term.shortDefinition,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.of(context).pop(term.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
