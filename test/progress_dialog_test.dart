import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:misora_note/features/component/custom_dialog.dart';

void main() {
  testWidgets('database download can be canceled before installation', (
    tester,
  ) async {
    late Completer<void> finish;
    late VoidCallback disableCancellation;
    var cancellations = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                finish = Completer<void>();
                await ProgressDialog.show<void>(
                  context,
                  title: 'Updating database',
                  onCancel: () {
                    cancellations++;
                    finish.complete();
                  },
                  task: (_, disable) {
                    disableCancellation = disable;
                    return finish.future;
                  },
                );
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );

    final start = find.text('Start');
    final dialog = find.byType(AlertDialog);
    final cancel = find.descendant(
      of: dialog,
      matching: find.byType(TextButton),
    );

    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(cancel).enabled, isTrue);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(cancellations, 1);
    expect(dialog, findsNothing);

    await tester.tap(start);
    await tester.pumpAndSettle();
    disableCancellation();
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(cancel).enabled, isFalse);
    finish.complete();
    await tester.pumpAndSettle();
    expect(cancellations, 1);
    expect(dialog, findsNothing);
  });
}
