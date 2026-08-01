import 'package:flutter/material.dart';

/// Shows one input per missing field (per stc-backend-flask's
/// REQUIRED_FIELDS shape: {"field","type","label"}), returns the filled
/// values keyed by field name, or null if cancelled. `type` is one of
/// "text" | "boolean" | "number" | "date" | "date-only".
Future<Map<String, dynamic>?> showMissingFieldsDialog(
  BuildContext context,
  List<Map<String, dynamic>> missingFields,
) {
  final controllers = <String, TextEditingController>{};
  final boolValues = <String, bool>{};
  for (final field in missingFields) {
    if (field['type'] == 'boolean') {
      boolValues[field['field'] as String] = false;
    } else {
      controllers[field['field'] as String] = TextEditingController();
    }
  }

  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        title: const Text('A few things are needed first'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in missingFields)
                if (field['type'] == 'boolean')
                  CheckboxListTile(
                    key: Key('missing-field-${field['field']}'),
                    title: Text(field['label'] as String),
                    value: boolValues[field['field']],
                    onChanged: (v) => setState(() => boolValues[field['field'] as String] = v ?? false),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: TextField(
                      key: Key('missing-field-${field['field']}'),
                      controller: controllers[field['field']],
                      decoration: InputDecoration(
                        labelText: field['label'] as String,
                        hintText: (field['type'] == 'date' || field['type'] == 'date-only') ? 'YYYY-MM-DD' : null,
                      ),
                      keyboardType: field['type'] == 'number' ? TextInputType.number : TextInputType.text,
                    ),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            key: const Key('missing-fields-submit-button'),
            onPressed: () {
              final result = <String, dynamic>{};
              for (final entry in controllers.entries) {
                result[entry.key] = entry.value.text;
              }
              result.addAll(boolValues);
              Navigator.of(dialogContext).pop(result);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
}
