import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/widgets/wordmark.dart';

void main() {
  for (final width in [110.0, 320.0]) {
    testWidgets('Logo at width $width', (t) async {
      for (final scale in [1.0, 2.0, 3.0]) {
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: 50,
                    child: const Wordmark(),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
        expect(find.bySemanticsLabel('Out We Go'), findsOneWidget);
        final box = t.getRect(find.text('Out.We.Go'));
        final parent = t.getRect(find.byType(Wordmark));
        expect(box.right, lessThanOrEqualTo(parent.right + 0.1));
        expect(box.bottom, lessThanOrEqualTo(parent.bottom + 0.1));
      }
    });
  }
}
