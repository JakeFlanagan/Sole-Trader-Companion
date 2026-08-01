import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/features/items/missing_fields_dialog.dart';

void main() {
  testWidgets('collects text and boolean field values, returns them on submit', (tester) async {
    Map<String, dynamic>? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await showMissingFieldsDialog(context, [
              {'field': 'tracking_ref', 'type': 'text', 'label': 'Tracking reference'},
              {'field': 'has_photos', 'type': 'boolean', 'label': 'Has photos'},
            ]);
          },
          child: const Text('Open'),
        ),
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('missing-field-tracking_ref')), 'TRACK99');
    await tester.tap(find.byKey(const Key('missing-field-has_photos')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('missing-fields-submit-button')));
    await tester.pumpAndSettle();

    expect(result!['tracking_ref'], 'TRACK99');
    expect(result!['has_photos'], isTrue);
  });

  testWidgets('cancel returns null', (tester) async {
    Map<String, dynamic>? result = {'unset': true};
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await showMissingFieldsDialog(context, [
              {'field': 'tracking_ref', 'type': 'text', 'label': 'Tracking reference'},
            ]);
          },
          child: const Text('Open'),
        ),
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
