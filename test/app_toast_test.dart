import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/widgets/app_icon.dart';
import 'package:outwego/common/widgets/app_toast.dart';
import 'package:outwego/core/constants/sizes.dart';

void main() {
  test('errors and toasts with an action stay longer', () {
    expect(buildToast('a').duration, const Duration(seconds: 3));
    expect(buildToast('a', tone: ToastTone.error).duration,
        const Duration(seconds: 5));
    expect(buildToast('a', actionLabel: 'Open', onAction: () {}).duration,
        const Duration(seconds: 5));
  });

  test('a toast with an action does not stay forever', () {
    expect(
        buildToast('a', actionLabel: 'Open', onAction: () {}).persist, isFalse);
  });

  test('bottomGap lifts the toast above bottom controls', () {
    final margin = buildToast('a', bottomGap: AppSizes.swipeButtonsHeight)
        .margin as EdgeInsets;
    expect(margin.bottom, AppSizes.space12 + AppSizes.swipeButtonsHeight);
  });

  testWidgets('shows the message and one icon per tone', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => context.toast('Saved', tone: ToastTone.success),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    expect(
        find.byWidgetPredicate((w) => w is AppIcon && w.icon == AppIcons.done),
        findsOneWidget);
  });
}
