import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';

/// Kolom keterangan dengan saran otomatis dari nama yang pernah dipakai.
///
/// Teks yang diketik owner dibaca lewat [controller] milik layar pemanggil.
class NoteField extends StatefulWidget {
  /// Pengendali teks. Dibuat dan dibuang oleh layar pemanggil.
  final TextEditingController controller;

  /// Keterangan yang pernah dipakai, dipakai sebagai saran.
  final List<String> suggestions;

  const NoteField({
    super.key,
    required this.controller,
    required this.suggestions,
  });

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// Saran yang mengandung teks yang sedang diketik (huruf besar atau kecil sama saja).
  Iterable<String> _filterSuggestions(TextEditingValue value) {
    final typed = value.text.trim().toLowerCase();
    if (typed.isEmpty) {
      return const [];
    }
    return widget.suggestions.where(
      (suggestion) =>
          suggestion.toLowerCase().contains(typed) &&
          suggestion.toLowerCase() != typed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsBuilder: _filterSuggestions,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: AppStrings.noteLabel,
            border: OutlineInputBorder(),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      minTileHeight: AppSizes.buttonHeight,
                      title: Text(option),
                      onTap: () => onSelected(option),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
